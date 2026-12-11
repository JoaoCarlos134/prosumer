#!/bin/bash
# Fila de 11/12/2026 (versao 0.6.4 do README): refaz no servidor so o que quebrou em 18/11 por bug de script, com os
# portoes de 18/11 em docs/projeto/PILOTOS_F1_F2.md (nada muda neles). Rodar UMA vez:  bash fila_064.sh
#   - Crossformer e Mamba (caminho da TSLib, conserto 0.6.3): o 04 pula o que ja esta em tempos_redes_*.json, entao
#     relancar G5 (V4) e G6 (V3, 3 sementes) roda so essas duas redes; depois as mesmas avaliacoes de 18/11.
#   - V9 (Time-LLM com LLaMA-7B e a ablacao sem LLM; conserto 0.6.3: LLM congelado em float32), depois a avaliacao
#     do piloto (piloto_comum.py, como o piloto de 10/10).
# Mudancas em relacao a fila_18nov.sh (de onde vem o sub() e os caminhos):
#   - as dependencias das avaliacoes em jobs de CPU de 18/11 ($A_v4, $B_V3) sairam (terminaram em 19-20/11);
#   - limites das particoes mudaram desde 18/11 (gpu_dev 4 h, gpu_sim 8 h, gpu_train 1 dia, gpu_unlimited sem
#     limite): --time e um limite real por job, e todo job leva --deadline (acesso ao servidor acaba em 18/12);
#   - duas pistas de GPU (decisao do usuario em 11/12: as regras do servidor mudaram, as duas GPUs estavam livres;
#     "usar o maximo de GPU, mas nao as duas por muito tempo"): pista GPU com V4, V3 (jobs curtos, so duas redes
#     cada) e a ablacao do V9 sem LLM (sem a passagem pelo LLaMA, curta); pista GPU2 so com o V9 LLaMA (o mais
#     longo: o teste de 2 passos passou de 30 min, a inferencia em todas as janelas roda o LLaMA); as duas so se
#     sobrepoem enquanto a pista GPU durar. O V9 LLaMA vai para gpu_unlimited com limite de 5,5 dias (cabe antes do
#     prazo); se nao terminar, falha sozinho e o registro diz por que (nada de encurtar o treino).
#   - ordem de corte do prompt (job 6, job 5, semente 44) fica com o --deadline: o Slurm nao inicia o que nao cabe.
set -u
PROJ=$HOME/Projeto_IA; REPO=$PROJ/prosumer; BENCH=$REPO/experimentos/testes_previsao
S=$BENCH/vm/slurm; V=$HOME/.venvs; LOGS=$PROJ/logs; IDS=$LOGS/fila_064.ids
PRAZO=${PRAZO:-2026-12-17T18:00}
T_V4=${T_V4:-08:00:00}; T_V3=${T_V3:-08:00:00}; T_V9=${T_V9:-5-12:00:00}; T_V9S=${T_V9S:-1-00:00:00}
[ -e "$IDS" ] && { echo "ja submetida ($IDS); apague o arquivo para submeter de novo"; exit 1; }
: > "$IDS"
ULT_GPU=""; ULT_GPU2=""

# sub NOME PISTA PARTICAO TEMPO CPUS MEM GPU(0/1) DEPS EXPORTS COMANDO   (o de fila_18nov.sh + --deadline, pista GPU2)
sub() {
  local nome=$1 pista=$2 part=$3 tempo=$4 cpus=$5 mem=$6 gpu=$7 deps=$8 exp=$9; shift 9
  local dep="" ult=""
  case $pista in GPU) ult=$ULT_GPU;; GPU2) ult=$ULT_GPU2;; esac
  [ -n "$ult" ] && deps="${deps:+$deps:}$ult"
  [ -n "$deps" ] && dep="--dependency=afterany:$deps"
  local g=""; [ "$gpu" = 1 ] && g="--gres=gpu:1"
  local id
  id=$(sbatch --parsable --job-name="$nome" --partition="$part" --time="$tempo" --deadline="$PRAZO" \
       --cpus-per-task="$cpus" --mem="$mem" $g \
       $dep --output="$LOGS/%x-%j.out" --export="ALL${exp:+,$exp}" "$S/22_cmd.sh" "$*") || { echo "FALHOU sbatch $nome"; exit 1; }
  echo "$id $nome pista=$pista deps=${deps:-nenhuma} :: $*" | tee -a "$IDS"
  case $pista in GPU) ULT_GPU=$id;; GPU2) ULT_GPU2=$id;; esac
  ULTIMO=$id
}
PB=$V/prosumer/bin/python; PP=$V/previsao/bin/python; PG=$V/previsao_gpu/bin/python
X=DISPOSITIVO=cuda

# ---------------------------------------------------------------- pista GPU: V4 e V3 (linhas 48-53 de fila_18nov.sh)
sub g5_v4_redes GPU gpu_train "$T_V4" 6 20G 1 "" "$X,BENCH_TESTE=v4,BENCH_SAIDA=resultados_v4" "$PP 04_redes_treinadas.py casas_prod casas_cons --regimes A,B"; G5=$ULTIMO
G6=""
for s in 42 43 44; do
  sub g6_v3_redes_s$s GPU gpu_train "$T_V3" 6 20G 1 "" "$X,SEMENTE=$s,BENCH_SAIDA=resultados_v3_s$s" "$PP 04_redes_treinadas.py"
  eval "G6_$s=$ULTIMO"
done

# ---------------------------------------------------------------- pista GPU2: V9 (linhas 54-55)
sub g7_v9_llama GPU2 gpu_unlimited "$T_V9" 6 80G 1 "" "$X" "$PG piloto_timellm.py llama7b casas_cons"; G7L=$ULTIMO
# ablacao no fim da pista GPU (depois da semente 44)
sub g7_v9_llama_semllm GPU gpu_train "$T_V9S" 6 80G 1 "" "$X" "$PG piloto_timellm.py llama7b semLLM casas_cons"; G7S=$ULTIMO

# ---------------------------------------------------------------- avaliacoes (linhas 100-107, sem $A_v4/$B_V3)
ULT_GPU=""; ULT_GPU2=""
sub e_v4 E gpu_dev 04:00:00 4 20G 0 "$G5" "BENCH_TESTE=v4,BENCH_SAIDA=resultados_v4" "$PP 07_ensemble.py && $PP 05_avalia.py && $PP confere_servidor.py v4"
EV3=""
for s in 42 43 44; do
  eval "g=\$G6_$s"
  sub e_v3_s$s E gpu_dev 04:00:00 4 20G 0 "$g" "BENCH_SAIDA=resultados_v3_s$s" \
      "cp -n ../resultados_v3_base/previsoes/*.parquet ../resultados_v3_s$s/previsoes/ && $PP 07_ensemble.py && $PP 05_avalia.py"
  EV3="${EV3:+$EV3:}$ULTIMO"
done
sub e_v3 E gpu_dev 01:00:00 2 8G 0 "$EV3" "" "$PP confere_servidor.py v3"
sub e_v9 E gpu_dev 01:00:00 2 8G 0 "$G7L:$G7S" "" \
    "$PB piloto_comum.py Time-LLM-LLaMA7B casas_cons A; $PB piloto_comum.py Time-LLM-semLLM-LLaMA7B casas_cons A"
echo "submetidos: $(wc -l < "$IDS") jobs; lista em $IDS"
