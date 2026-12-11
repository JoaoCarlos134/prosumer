# Histórico do projeto (diário de 05/10 a 07/12/2026)

Texto movido VERBATIM do `CLAUDE.md` em 17/10/2026, quando o `CLAUDE.md` passou a ter só as regras e o estado
atual. Cada seção é o estado daquela data; números e decisões posteriores podem tê-la superado (ver o
`CLAUDE.md`, o `PILOTOS_F1_F2.md` e o `experimentos/testes_previsao/LEIA-ME.md`).

## Cabeçalho original do CLAUDE.md

Snapshot written on 2026-10-05 from the CPU-only work machine; state, findings and next steps updated on 2026-10-06 after the v2 +
batch 2 run finished on the GPU machine. This repo is the exported, anonymized subset needed for the TCC, the
future master's and the `prosumer` library (called `prossumidor` until 2026-10-09; GitHub repo renamed to
`JoaoCarlos134/prosumer` on 2026-10-11, the old URL redirects; the clones were renamed to `prosumer` the same day (a
script also fixed the editable install, graphify's root and the Claude Code memory); on each clone run `git remote set-url origin https://github.com/JoaoCarlos134/prosumer.git`). The user (João) works in English with Claude. The LIBRARY (`src/prosumer/`,
`tests/`, README, pyproject) is in English since 2026-10-09; project docs, benchmark scripts and their
comments stay in Portuguese (code comments without accents) — keep that convention there.

### State (2026-10-06) — v2 + lote 2 COMPLETOS na maquina com GPU (GPU)

A rodada acabou. Tudo o que a v2 e o lote 2 previam esta feito, em GPU, sem falhas pendentes:
52 entradas de rede treinada (todas com `dispositivo` anotado), 25 fundacionais v1 + 28 do lote 2,
131 linhas em `resultados/metricas.csv`, 7 figuras e os quatro CSVs de metricas regenerados.
Os 9 modelos que tinham rodado em CPU na máquina de CPU foram refeitos em GPU para paridade de hardware.

Detalhes do protocolo, dos resultados e dos seis defeitos corrigidos no caminho:
`experimentos/testes_previsao/LEIA-ME.md` (reescrito para a v2 em 06/10/2026).
Desvios de instalacao dos quatro ambientes: `experimentos/testes_previsao/ambientes/LEIA-ME.md`.

Dois pontos que mudam numeros e precisam estar no texto do TCC:

- **TiDE nao usava o clima** nas versoes anteriores (LayerNorm sobre `temporal_width` apagava a
  amplitude das exogenas hora a hora). Corrigido com `layernorm=False`: skill em B de +0,07 para
  +0,487, em C para +0,356. Antes era a unica excecao no teste C x B; agora as 15 comparacoes dao
  significativas.
- **Normalizacao ajustada sobre o teste.** O `local_scaler_type` do NeuralForecast normalizava sobre
  todo o quadro, teste incluido. Trocado por `comum.normaliza_por_treino` (so treino anterior a
  validacao), com regressoes em `scripts/test_auditoria.py`. Efeito pequeno nos numeros, mas o
  procedimento anterior nao era defensavel. As entradas de B e C carregam o selo `normalizacao`.

### Findings so far

**v1 (corte unico):** a entrada de clima importa ~10x mais que o modelo (vao A->B ~0,40 contra ~0,03
entre modelos); um linear sobre uma variavel fisica chega a +0,42; fundacionais zero-shot empatam com
os treinados; SparseTSF (32 parametros) empata no consumo; LSTM/GRU so com historico perdem da
persistencia de ceu claro nas usinas.

**v2 (origem movel, 36 modelos, numeros de 06/10/2026 — registro; atuais, com o passo T, em `metricas.csv` e na
planilha do congresso: a mediana caiu para +0,508 e 2a nas usinas em B, atras do TiRex-2 +0,509, empatada):**

- A escada das usinas: melhor em **A +0,141** (TiRex-2) -> **C +0,372** -> **B +0,515** (mediana de
  todos nos dois ultimos). LightGBM nos cinco regimes: A +0,084, C-gfs +0,274, C +0,330,
  B-curto +0,469, B +0,480.
- A previsao real fecha **62%** do vao A->B no LightGBM e **72%** na mediana dos 12 modelos com os tres
  regimes. (A figura de regimes imprime a mediana; nao confundir com o numero do LightGBM.)
- O que falta e **qualidade da previsao, nao treino curto**: B-curto x B nao e significativo
  (Holm 0,081 no LightGBM, 0,070 no linear fisico). ECMWF ganha do GFS (C-gfs x C, p < 0,001).
  C x A e C x B significativos em todas as comparacoes (13/13 e 15/15).
- **Fundacionais lideram os tres casos no regime A.** Melhor ranking medio: Toto-2.0-313m (3,0),
  depois a mediana (4,3) e o TiRex-2 (6,3). TiRex-2 e o melhor modelo individual nas usinas nos tres
  regimes. Toto-2.0-313m e o 1o na geracao FV das casas; LightGBM o 1o no consumo.
- **Correcao da correcao sobre a mediana:** ela e 1a nas usinas em B e C, **2a** em A (o TiRex-2
  passou a frente) e na geracao FV, e **9a de 32** no consumo — ainda empatada com a melhor. Os textos
  antigos que dizem "5a no consumo" ou "nunca abaixo de 2o" estao desatualizados: o lote 2 acrescentou
  8 modelos fortes no consumo.
- Quantos empatam com o melhor (Holm >= 0,05): usinas A 3 de 33, B 1 de 15, **C nenhum de 15**;
  geracao FV das casas 21 de 32; consumo 9 de 32 (inclusive o SparseTSF de 32 parametros). O poder de
  separacao do teste muda muito de caso para caso.

## Machines

Duas maquinas, um repositorio. Trabalhar sempre em `main` (o ramo `correcoes-v2-gpu` foi juntado em
07/10/2026 e so fica como historico).

| | CPU | GPU |
|---|---|---|
| GPU | **nenhuma**: os quatro ambientes tem torch `+cpu` | GPU (torch cu128/cu130) |
| Ambientes | `~/.venvs/{previsao,lote2,lote2_hf,moirai}` iguais aos `.txt` congelados (conferido 07/10) + `~/.venvs/prossumidor` (biblioteca; **reinstalar** apos o nome novo: `uv pip install -e ".[dev,plots,lightgbm]"`, os extras mudaram de nome; os scripts agora citam `~/.venvs/prosumer`) | os quatro, ver `ambientes/LEIA-ME.md` |
| TTM (`tsfm_public.toolkit`) | **funciona** | quebrado (instala sem o subpacote) |
| Dados brutos / exportador | sim (`Projeto_IA/biblioteca_tcc/scripts/exporta_repo_prossumidor.py`) | nao |

O que roda em cada uma: biblioteca, avaliacao (`05_avalia.py`, `06_figuras.py`), referencias, LightGBM,
fundacionais zero-shot e o ajuste fino do TTM rodam bem em CPU (CPU). Redes treinadas em origem
movel e o TabPFN-TS ficam para a GPU (`DISPOSITIVO=cuda`); sem GPU o `historico/roda_lote2.py` pulava o
TabPFN-TS. Os venvs ficam fora da pasta sincronizada de proposito (milhares de arquivos sincronizando).

### Estado em 09/10/2026 a tarde (maquina com GPU): Smart App Control e o nome em ingles

Feito: reset para o `origin/main` reescrito (o HEAD antigo ficou no ramo local
`backup-pre-reescrita-2026-10-09`, mesmo conteudo do `c6b5726`); identidade git = endereco noreply do GitHub;
`classicos.txt` congelado e `previsao.txt` recongelado (torch `2.14.1+cu130`, + openpyxl, packaging 26.3);
**biblioteca renomeada para `prosumer` com a API em ingles** (mapa no topo da PROPOSTA_BIBLIOTECA.md);
`05b_resolucao.py`, `07_ensemble.py` e `piloto_comum.py` atualizados para a API nova; o
`metricas_por_resolucao.csv` regerado sai identico. Testes: 320 de 321 passam aqui (todo o teste de
regressao contra o `metricas.csv` incluido); o unico de fora e o de propriedade do hypothesis.

**O Smart App Control passou a bloquear (09/10, ~12:30) coisas que rodavam no dia anterior:**

- o `python.exe` do CPython 3.12.13 do uv (`~/AppData/Roaming/uv/python/cpython-3.12.13...`): todo venv 3.12
  parou. **Conserto aplicado:** Python 3.12.10 oficial (assinado, `winget install Python.Python.3.12`, em
  `~/AppData/Local/Programs/Python/Python312`). Nos venvs `previsao`, `lote2`, `lote2_hf` e `classicos` o
  `home` do `pyvenv.cfg` aponta para ele e o `Scripts/python(w).exe` foi trocado pelo lancador oficial
  (`Lib/venv/scripts/nt/`), porque o lancador do uv traz o caminho do interpretador antigo gravado dentro.
  Originais guardados como `pyvenv.cfg.uv31213.bak` e `Scripts/python.exe.uv.bak`. O `.venv` do repositorio
  foi recriado sobre o 3.12.10. O 3.11 (moirai) e o 3.14 do uv continuam rodando.
- **`torch 2.14.1+cu130` (`torch/lib/c10.dll`) em `previsao` e `lote2`: a GPU esta INUTILIZAVEL nativamente.**
  O `torch 2.8.0+cpu` do `lote2_hf` carrega. Testado num venv descartavel: **`torch 2.9.1+cu128` carrega e
  roda na GPU**; `2.14.1+cu126` tambem e bloqueado (`shm.dll`). Opcoes: (1) um ambiente novo com torch
  2.9.1+cu128 para a etapa A (terceira versao de torch no benchmark, declarar; as 52 + passo T ficam como
  estao); (2) WSL2 (a nota da memoria dizia "adiar ate o TTM/embarcado": este e o gatilho). Nunca desligar
  o Smart App Control (irreversivel). **Decidido 09/10: opcao (1).** Ambiente `~/.venvs/previsao_gpu`
  (= `previsao` com `torch==2.9.1+cu128`, congelado em `ambientes/previsao_gpu.txt`) e o que roda redes e
  modelos na GPU daqui para frente; `torch.cuda.is_available()` True, imports do benchmark ok (o
  `tsfm_public.toolkit` falta, como no `previsao`). Os scripts escolhem o ambiente pelo `VENVS`/nome: para a
  etapa A, chamar `~/.venvs/previsao_gpu/Scripts/python.exe` direto.
- `pyarrow 26.0.0`: bloqueado; o `.venv` usa `pyarrow==25.0.1` (o `classicos` ja tinha 25.0.1).
- `mypy` (compilado com mypyc, e o `librt` que ele usa): bloqueado. Rodar o mypy na CI ou na máquina de CPU.
- `hypothesis._native`: continua bloqueado (so o teste de propriedade de `test_contracts.py`).

Para rodar a suite aqui: `.venv/Scripts/python.exe -m pytest -p no:hypothesispytest --ignore=tests/test_contracts.py`.

**Etapa A (iniciada 09/10 a tarde):** registro em `docs/projeto/ESTUDO_ETAPA_A.md` (como funciona, o que
acrescenta, como rodar, piloto, decisao, para cada modelo). Ambiente: `~/.venvs/previsao_gpu` (+ o pacote de
cada modelo com `--no-deps`, refazendo o freeze). Feitos: **VisionTS++ PASSA** (FV das casas, 9o/48, empata com o
Toto-2.0-313m, p 0,14; devolve quantis) -> **entrou no benchmark em 09/10** (`03_fundacionais.py VisionTS++`,
no ~/.venvs/previsao_gpu, GPU; previsoes identicas as do piloto): **54 modelos, 251 linhas**; so as medianas do A
mudaram (+0,0002 a +0,001); regressao, 05b e as duas planilhas regeradas; **VisionTS nao passa**; **Moirai 1.1 nao passa**
(usa mal o clima: ultimo em B nas usinas; patch 16 da ~zero, so 32/64 valem no horario). **CycleNet PASSA** (Linear, ciclo de 24 h: 6o de 49 na FV das casas com 4.296 parametros,
empata, p 0,13, estavel em 3 sementes; +0,139 contra +0,033 do SparseTSF) -> **entrou no benchmark em 09/10** (em CPU: na GPU o gather nao e determinístico): **55 modelos, 254 linhas**.
**MOMENT nao passa** (3 tamanhos x 3 casos: terco de baixo; cabeca linear sobre codificador congelado). **Lag-Llama nao passa**
(10/10; contexto 32: FV das casas -0,037, 43o/50; consumo +0,084, 42o/51; subestima ~1/3; contexto 256 rodou
3 h 09 min sem terminar um caso e foi interrompido; ambiente proprio `~/.venvs/lagllama`, ver o ESTUDO). **DUET nao passa** (10/10; 3 casos: 26o-36o; menor, d_model 64: FV das
casas 16o/50, p 0,035; consumo 36o). **xLSTM nao passa** (10/10, NeuralForecast + `xlstm` --no-deps, CUDA_HOME = pasta do
torch; consumo +0,159 26o, FV +0,035, usinas -0,55; o `xlstm` foi DESINSTALADO depois: instalado, quebra o
`from neuralforecast import models` sem CUDA_HOME). **Crossformer PASSA** (10/10; TSLib em ~/.cache/tslib-repo,
receita oficial ECL; 1o de 52 nas usinas +0,150 e 2o na FV das casas +0,166, estavel em 3 sementes, deterministico
na GPU) -> **entrou no benchmark em 10/10** (`04_redes_treinadas.py`, dicionario `MULTIVARIADAS`, laco
`redes_proprias.treina_multivariado`, so regime A): **56 modelos, 257 linhas**; e o 1o nas usinas em A, a frente
do TiRex-2. No caminho: o laco multivariado interpolava a serie inteira (buraco no fim da entrada preenchido com o
dia previsto; 19 serie-dias no consumo, nenhum nas usinas/FV); corrigido e tudo refeito. **S-Mamba nao passa** (10/10; 19o-27o).
**Mamba PASSA** na FV das casas (10/10; TSLib MambaSimple, bloco em PyTorch puro no lugar do `mamba_ssm`; +0,133,
10o/51, p 0,064; empata nas 3 sementes; 0,24 M param.; usinas 4o +0,121; lento: varredura sequencial, 2 h nas usinas)
-> **entrou no benchmark em 11/10** (dicionario `MULTIVARIADAS` do 04, deterministico na GPU): **57 modelos, 260 linhas**.
**TimeGrad nao passa** (11/10; pytorch-ts oficial no `~/.venvs/lagllama`; 12o-40o, a mediana subestima 19-28%).
**Regra do usuario (10/10): de dia a maquina fica livre (estudo, revisao, scripts, testes leves); rodadas pesadas de
GPU/CPU vao para a fila da noite** (`scripts/fila_noite.sh`, log em `resultados/log_fila_noite_*.txt`).
**Time-LLM nao passa** (11/10, consumo A: GPT-2 +0,043, 49o/53; sem o LLM +0,122, 41o: o LLM PIORA, p < 0,001,
como Tan et al. 2024). **LLMTime nao passa** (Qwen2.5-1.5B base: -0,056, 52o/53, vies -37%, 3 h 09 min de GPU).
Etapa A fechada nesta maquina; falta so o TimeGPT (espera a decisao do usuario: API paga, envia dados).
Teste de fumaca da GPU no `previsao_gpu`: NHITS treina e preve em 2,6 s.

**Revisao de eficiencia (09/10):** (1) `04_redes_treinadas.py` decidia o que pular olhando so o
`tempos_redes_<casos da linha de comando>.json`: `04 casas_cons` sozinho retreinaria ~30 redes. Agora le todos
os `tempos_redes_*.json`; os logs compartilhados (03/03b/03c/04) releem o arquivo antes de gravar
(`comum.grava_tempos`). (2) Redes proprias e o laco de treino num modulo so, `redes_proprias.py`, usado pelo 04 e
pelos pilotos (conferido em CPU: previsoes identicas as do codigo antigo); o piloto do VisionTS++ chama a funcao
do benchmark. (3) `atualiza.py`: um comando para 07 -> 05 -> 06 -> 05b -> planilhas -> regressao, cada um no seu
ambiente, ~50 s (eram seis comandos em tres ambientes). (4) Filas antigas em `scripts/historico/`. (5) Um ambiente
de GPU so (`previsao_gpu`; o `etapa_a` foi juntado). O pos-processamento nunca foi gargalo (~50 s); o custo real
e treino, memoria e retrabalho. Ainda duplicado de proposito: a mascara de horas avaliadas existe no 05_avalia e
na copia do teste de regressao (o teste e a checagem independente; sai quando a mascara for para a biblioteca).

**AutoARIMA (F1 d):** medicao de `usinas|B` com a configuracao reduzida iniciada 09/10 as 12:42 no
`classicos`; o Claude Code matou o processo por falta de memoria da maquina por volta das 13:10
(~28 min, sem nenhuma dobra gravada; usava ~17 GB). Refeito as 15:13 com a maquina vazia (22,7 GB livres, so o
VS Code aberto): morto de novo por falta de memoria antes das 15:43, sem nenhuma dobra gravada. Ja roda com
`n_jobs=1`, entao e o proprio ARIMAX (com as exogenas de clima, ~60 mil pontos por serie) que passa de
~20 GB em menos de 30 min. **Leitura para o portao (< 2 h/caso):** nesta maquina o AutoARIMA com exogenas
nao cabe nem na configuracao reduzida; nao soltar os seis. Proximo passo possivel, antes de declarar
inviavel: um piloto de memoria (uma serie, uma dobra, medindo o pico) ou rodar na máquina de CPU.

### Estado em 09/10/2026 (fim da sessao na maquina com GPU)

`metricas.csv` tem **243 linhas e 51 modelos**. Entraram nesta sessao: regime B das casas (completo),
8 redes do passo T, 4 classicos do sklearn e 3 dos 4 classicos estatisticos.

**O que esta COMPLETO:** regime B das casas (24 redes + TiRex-2 + TabPFN-TS); as redes do passo T
(DeepAR, FEDformer, Autoformer e Informer em A/B/C; TimeMixer, TimeXer e TimesNet so em A);
Ridge, RandomForest, MLP e kNN em todos os casos e regimes; AutoETS, AutoTheta e MSTL nos tres casos.

**O que FALTA, e e a unica coisa pendente do passo T:** `AutoARIMA` em 6 combinacoes
(usinas B e C, casas_prod A e B, casas_cons A e B). Com os padroes do StatsForecast levou 15,2 h em
usinas|A; a configuracao reduzida (`approximation=True`, ordens limitadas) esta no `02b_classicos.py`
mas **nunca foi medida ate o fim** — a medicao em usinas|B foi interrompida. Medir UM caso antes de
soltar os seis. Rodar com `python 02b_classicos.py <caso> --regimes <A|B> --modelos AutoARIMA`,
um por processo.

**Custo dos classicos estatisticos nesta serie horaria (vale como resultado):** AutoETS cobre os tres
casos em 250 s; AutoTheta precisa de 4,8 h em usinas|A (139 s e 622 s nas casas); MSTL 2,3 h em
usinas|A; AutoARIMA 15,2 h em usinas|A no padrao. A familia e pouco pratica nesta resolucao.

**Bloqueios desta maquina (nao existem na máquina de CPU):**

- O App Control bloqueia o `_native` do `hypothesis`, e o plugin do pytest carrega o hypothesis
  sempre: **a suite da biblioteca nao roda aqui**, nem com `-p no:hypothesis`. Ja esta na ultima
  versao, entao reinstalar nao muda os bytes. Rodar `pytest` na máquina de CPU ou deixar para a CI. O teste de
  regressao contra o `metricas.csv` nao foi executado nesta ultima rodada por causa disso.
- O mesmo bloqueio tirou o `torch 2.11.0+cu128` do ambiente `previsao`, que foi para `2.14.1+cu130`.
- TimeLLM saiu do conjunto de redes: estoura o commit charge (limite 40,8 GB, folga ~13 GB) e derrubou
  a maquina quatro vezes. Ver o comentario no `04_redes_treinadas.py`.

**Armadilha de automacao, para nao repetir:** `subprocess.run(timeout=...)` marcou as etapas como
canceladas mas **nao matou os processos filhos** — AutoTheta e MSTL seguiram rodando soltos e
terminaram horas depois. Dois efeitos: um runner que espera `FIM` de outro pode esperar para sempre (foi
o que deixou 13 h sem produzir nada), e dois processos do mesmo script sobrescreviam o
`tempos_classicos.json` (corrigido: agora rele o arquivo antes de gravar).

### Cuidados novos de 08/10/2026 (maquina com GPU)

- **O ambiente `previsao` esta com `torch 2.14.1+cu130`, nao mais 2.11.0+cu128.** A politica de
  Controle de Aplicativo do Windows passou a bloquear o `torch/lib/shm.dll` da versao antiga de forma
  persistente (`WinError 4551`; nao e o bloqueio transitorio de primeiro acesso, e reescrever o arquivo
  nao resolve). As 52 entradas originais de rede treinada sao de 2.11.0 e as do passo T sao de 2.14.1 —
  confundimento de versao a declarar. Nao desliguei o Smart App Control: no Windows e irreversivel e
  havia alternativa. Se um dia faltar alternativa, o caminho e o WSL2, nao desligar a protecao.
- **AutoARIMA so roda com configuracao reduzida.** Com o padrao levou 15,2 h em `usinas|A`. Agora usa
  `approximation=True` e ordens limitadas; a configuracao fica em cada entrada de
  `tempos_classicos.json`. Medir um caso antes de soltar os seis.
- **Memoria e o gargalo desta maquina, nao a GPU.** Tres rodadas morreram por falta de RAM (lote de 32
  do Time-MoE = 13 GB; redes do passo T junto com os classicos; o TimeLLM carrega um LLM). Rodar em
  lotes pequenos, um processo por lote, e nao misturar fila de CPU com fila de GPU.

## Where to continue (handoff de 07/10/2026, maquina so de CPU)

Feito em 07/10: ramo juntado em `main`; CI consertada (venv do setup-uv, nao `--system`); pre-commit com
mypy 2.4 e `.gitattributes` LF; **teste de regressao** `tests/test_regressao_benchmark.py` (recalcula as 131
linhas de `metricas.csv` com a biblioteca, igualdade numerica; 184 testes no total); plano do TCC em
`docs/proposta/Plano_TCC_simples.tex`; aba Testaveis e `Comparacao_modelos_regimes_A_B.xlsx` em
`docs/literatura/`; casas identificadas (CC0, Dingle). **O que isso muda na biblioteca** esta na secao 5c
de `docs/proposta/PROPOSTA_BIBLIOTECA.md` — ler antes de mexer em `contratos`, `protocolo` ou adaptadores.

**PLANO (revisao de 09/10/2026). Fonte: `docs/proposta/Plano_TCC_simples.tex` (secoes 4-8).**
Prioridade: a BIBLIOTECA. Artigos sao subprodutos e nao atrasam a E2. Regra: toda melhoria comeca por um
PILOTO curto (1-4 h, um caso) e so vira trabalho completo se passar no PORTAO. Nada de rodada longa as cegas.

Pilotos ja feitos em 09/10 (sobre as previsoes gravadas, sem rodar modelo; ver PROPOSTA 5c):
- Correcao de vies causal (fator = real/previsto dos ultimos 14 dias, por serie): no CONSUMO leva o vies
  dos fundacionais de ~-20% a <1% e sobe a mediana de +0,191 para +0,207 (empata com o LightGBM); na
  GERACAO SOLAR piora ate -0,10 (Chronos-2 casas_prod B de +0,214 para +0,113). => so para consumo.
- Como combinar: escolher o melhor da dobra anterior piora em todos os 7 testes (ate -0,23); top-5/top-10
  instavel. => mediana de todos como saida; a biblioteca NAO escolhe modelo.
- Resolucao (consumo, LightGBM): hora R2 0,37 / skill +0,21; pico 17-20h 0,35 / +0,16; noite-dia 0,69 /
  +0,12; dia 0,58 / +0,10 (mediana +0,01; media 7 dias +0,04). 20 casas somadas: R2 0,64.

Pilotos feitos na máquina de CPU em 09/10 a tarde (scripts `piloto_*.py`; saidas em `resultados/pilotos/`, FORA de
`previsoes/`: nao entram na mediana nem no metricas.csv; resumo em `resultados/pilotos/resumo.json`):
- **FlowState** (IBM, 9,1 M param., zero-shot, CPU): consumo A +0,192 (8o/47, empata com o melhor, p 0,098);
  FV casas A +0,134 (7o/47); usinas A +0,114 (5o/49). PASSOU o portao e ENTROU no benchmark em 09/10
  (`03_fundacionais.py FlowState`; as 3 previsoes do piloto foram gravadas com o mesmo `comum.grava`, janelas
  conferidas): 52 modelos, 246 linhas; mediana em A subiu 0,0003-0,0017; 3o no ranking geral do congresso. Melhor que
  o TTM na geracao solar (+0,134 x +0,119; +0,114 x +0,092): segundo candidato pequeno (Raspberry Pi; nao cabe
  no ESP32). ~0,4 s por janela em CPU. Devolve quantis (util no piloto F2c). So roda na máquina de CPU.
- **Ajuste fino do TTM-r2** (F2e, origem movel, so dados anteriores a dobra): PIORA nos 3 casos. So a cabeca,
  lr 1e-4: consumo +0,181 (zero-shot +0,191), FV +0,100 (+0,119), usinas +0,075 (+0,092). Decoder + cabeca,
  lr 1e-3: consumo +0,148. => F2e REPROVADO com evidencia para o TTM: a biblioteca usa o TTM sem ajuste.
  (Ajuste fino do Chronos nao foi testado.)
- **GPU x CPU** (sobre as previsoes gravadas): o MELHOR modelo de cada teste roda em CPU (TiRex-2, Toto-2.0-313m,
  Chronos-2, LightGBM). A mediana so dos modelos de CPU (sem redes treinadas e TabPFN-TS) fica igual ou melhor
  em 4 dos 7 testes (consumo A +0,200 x +0,191) e no maximo 0,016 abaixo (usinas B). => a biblioteca e o
  aplicativo rodam SO EM CPU; a GPU so serve ao benchmark (etapa A e redes).

Feito em 09/10 (F1 b e c), com o codigo na BIBLIOTECA primeiro:
- `prosumer.metrics.by_resolution` (+ `daily`, `by_blocks`, `hour_window`, `DEFAULT_LEVELS`; blocos configuraveis
  para a tarifa branca) e `prosumer.postprocessing.correct_bias` (bloqueada para geracao). 321 testes.
  (Nomes atuais; na epoca eram `prossumidor.metricas.por_resolucao` e `posprocessamento.corrige_vies`.)
- Benchmark: `05b_resolucao.py` -> `resultados/metricas_por_resolucao.csv`; `07_ensemble.py` grava
  `Ensemble-mediana-corrigida` so no consumo (mesmo algoritmo; teste confere biblioteca == benchmark).
  53 modelos, 248 linhas. A corrigida e a 1a no consumo A (+0,207) e B (+0,208), vies ~-0,5%.
- **O melhor modelo muda com a resolucao.** Consumo A: corrigida na hora, mas Timer-XL-84m no dia/noite (+0,143),
  no pico (+0,202) e no dia (+0,146). Consumo B: Ridge no dia/noite e no dia. Geracao solar: o R2 do DIA e MENOR
  que o da hora (FV casas 0,36 x 0,43; usinas A 0,48 x 0,74): por hora a forma do dia de sol e previsivel, o
  total do dia depende das nuvens. Aba "Por resolucao" da planilha do congresso; 5c da PROPOSTA.

~~Pendente na maquina de CPU: piloto F2c de faixas com os quantis do FlowState~~ **feito 16/10/2026**, ver "Estado em
16/10/2026 (CPU)" abaixo.

| Etapa | Horas | Onde | O que, e o PORTAO |
|---|---|---|---|
| F0 Decisoes | 0 | — | Idioma DECIDIDO (internacional + camada BR, ver Ground rules). Pendentes: licenca (do autor, antes da E6); permissao por escrito do professor para os dados das usinas; comprar Raspberry Pi 5 + ESP32 |
| F1 Fechar o teste | 17 | ver linha | (a) ~~maquina com GPU: congelar `classicos` e atualizar `previsao.txt`~~ **feito 09/10**. (b) avaliacao por resolucao (hora, noite-dia, pico 17-20h, dia) no `05_avalia.py` e aba na planilha do congresso, 3 h. (c) `Ensemble-mediana-corrigida` so no consumo (correcao de vies acima), 2 h. (d) AutoARIMA: medir 1 caso com a config reduzida; PORTAO < 2 h/caso -> rodar os 6 e refazer `usinas|A` reduzido; senao relatar como inviavel em resolucao horaria. (e) MLP: piloto de ajuste em casas_prod A (alpha maior, validacao temporal); PORTAO ganho >= 0,05 e estavel, senao rotular "sem ajuste". (f) TimesFM-3, FlowState (CPU), BuildingsBench (so consumo): piloto em casas_cons A; PORTAO entrar no grupo da frente, senao parar |
| **A Modelos pendentes** | 40 | GPU e CPU | Os 13 pendentes (Moirai 1, CycleNet, VisionTS, MOMENT, Lag-Llama, DUET, Crossformer, Mamba/S-Mamba, xLSTM, TimeGrad, Time-LLM, LLMTime, TimeGPT): para CADA um, estudar como funciona (artigo, matematica), o que pode acrescentar e como fazer rodar; depois piloto num caso. **Regra do usuario (09/10): nao descartar modelo sem estudo + evidencia.** PORTAO para o teste completo: empatar com o melhor num caso ou trazer algo que nenhum outro traz (clima sem treino, tamanho de embarcado, faixa, dependencia entre series). Tabela com o porque de cada um: secao 7 do plano |
| F2 Pilotos de melhoria | 22 | CPU | Cada um num caso; PORTAO skill +0,02 (ou faixa calibrada): (a) combinar 2-3 NWP no regime C (IFS + AIFS + GFS/ICON, Open-Meteo Previous Runs; conferir arquivo) com LightGBM nas usinas; (b) estimar inclinacao/azimute de cada telhado pelos dados (`legado/.../a1_geometry.py`) e usar POA no B das casas; (c) quantis: LightGBM quantilico + quantis do Chronos-2, medir CRPS e cobertura; (d) atualizacao ao meio-dia (pico 17-20h); (e) ajuste fino do TTM (granite-tsfm completo); (f) modelo direto para o total do dia (consumo) |
| F2b Levar para a biblioteca | ~40 | qualquer | so os pilotos que passaram |
| E2 Versao 0.1 | 120 | qualquer | ~~Trocar nomes e API para ingles~~ **feito 09/10** (`prosumer`). Portar o protocolo (normaliza_por_treino, interpolacao CAUSAL so do historico, mascara de horas, corte de negativos, exogenas, passo regular), metricas em varias resolucoes, `ranking()` e `empata_com_melhor()`, `fisica`, `io` (Fronius, medidores, clima: NASA, estacao local, Open-Meteo com checagem de cobertura), `qualidade` (verificacao do relogio pelo sol, proveniencia/licenca), `previsao` com metadados (GPU, licenca, envio de dados), mediana como saida (+ correcao de vies no consumo), `data.dingle_houses()` |
| E3 Checagem 1 | 30 | qualquer | o benchmark refeito so com a biblioteca bate com as 243 linhas |
| E4 Versao 0.2 | 130 | qualquer | diagnostico; embarcado (TTM, SparseTSF, Ridge/RandomForest via emlearn, previsao do dia e por bloco de tarifa) |
| E5 Hardware | 50 | — | Raspberry Pi 5 e ESP32 |
| E6 Versao 0.3 | 110 | qualquer | economia: tarifas por horario genericas + modulo brasileiro (tarifa branca, bandeiras, Lei 14.300); documentacao em ingles + guia em portugues; licenca escolhida pelo autor; publicacao |
| **App: o TCC (ultimo passo)** | 120 | qualquer | So com a biblioteca pronta. Aplicativo facil de usar que recebe os dados do usuario (inversor, medidor, conta de luz) e faz a analise completa: qualidade (com relogio pelo sol), diagnostico, previsao comparada (mediana, regimes, resolucoes), economia, modelo para aparelho, e um relatorio. Duas formas, ambas ja feitas pelo autor: pagina web local em Streamlit como `1Projects/Keyword_map` (SciKeywordMap) ou programa de computador como `1Projects/Loom` (FastAPI + pywebview, sem servidor nem admin). Usa so a interface publica da biblioteca. PORTAO: um usuario sem programar faz a analise do comeco ao fim. Por isso a E2 ja desenha a API pensando nele: uma chamada que faz a analise completa e devolve um relatorio |
| E7 Escrita | 80 | — | em paralelo; o TCC descreve o APLICATIVO, a biblioteca por tras dele e as checagens |

**Pilotos F1/F2 feitos em 11/10/2026 (casa, CPU, minutos cada; detalhes em `docs/projeto/PILOTOS_F1_F2.md`):**
PASSAM: **F2(a)** varias previsoes do tempo no C das usinas (LightGBM com 6 NWP +0,373, 1o de 24, a frente da
mediana; IFS+GFS+ICON +0,365; AIFS +0,047 sobre o IFS com o mesmo treino curto; arquivo extra em
`dados/previsao_tempo_extra.parquet` via `08b_previsao_tempo_extra.py`); **F2(d)** previsao do pico 17-20 h do
consumo emitida ao meio-dia (+0,265 x +0,237 do melhor das 00:00, p 0,023); **F2(c)** faixas calibradas no regime A
em todos os casos (TimesFM-3 nos tres; Chronos-2 e LightGBM quantilico em dois cada); no C erram a calibracao por
< 1 ponto alem da tolerancia (calibracao conformal a pilotar). NAO PASSAM: F1(e) MLP ajustado (instavel entre
sementes: -0,22 / +0,13 / -0,07); F1(f) TimesFM-3 (+0,184 no consumo, 16o; ~igual ao 2.5); F2(b) geometria do
telhado (LightGBM piora -0,029; inclinacao no limite da grade); F2(f) total do dia direto (empata com o melhor
somado, +0,147 x +0,146). BuildingsBench (L +0,127 no consumo, 40o; faixas descalibradas; instalado com --no-deps no
`previsao_gpu`, pesos em `~/.cache/buildingsbench`). PENDENTES: F1(d) AutoARIMA na máquina de CPU (**o ambiente `classicos` foi bloqueado aqui em
11/10**: Smart App Control no `statsmodels/_smoothers_lowess`); FlowState nas faixas (CPU).

**E2/E3 comecou (11/10/2026): o protocolo do benchmark vem da biblioteca.** `comum.dobras`, `dias_teste`, `janelas`,
`normaliza_por_treino` e `05_avalia.real` viraram envelopes finos de `prosumer.protocol` (`folds`, `DayAhead` com
preenchimento causal, mascara de validade, covariaveis e `min_history`; `standardize_by_training`) e de
`prosumer.metrics.evaluated_mask`. `tests/test_benchmark_protocol.py` guarda a v2 CONGELADA e exige igualdade exata
nos 3 casos e regimes (15 testes); `atualiza.py` regera tudo identico. Os ambientes congelados nao tem a biblioteca
nem o pandera: o `comum.py` poe o `src/` no caminho e monta a serie sem validar (pandera e scipy sao importados so
onde sao usados). Fuso fixo da grade: usinas `Etc/GMT+3`, casas `Etc/GMT` (ver `comum.FUSO`). Mesmo hash das janelas
em .venv, previsao, previsao_gpu, lagllama, lote2 e lote2_hf. O ambiente `moirai` deixou de ler parquet
(Smart App Control no `_parquet` do pyarrow 25.0.1 cp311): **consertado** com pyarrow 24.0.0, `moirai.txt` recongelado. **`prosumer.physics` feito (11/10):** posicao do sol, ceu claro de Haurwitz, vetor medio do sol, Erbs, POA
isotropica e ajuste de orientacao, so numpy (o pvlib virou extra opcional: o h5py dele esta bloqueado aqui). O
`comum.ghi_ceu_claro` e o `piloto_geometria` usam a biblioteca; o ceu claro sai IDENTICO bit a bit (soma de Kahan
como o pandas; teste de paridade) e o C refeito pelo piloto multi-NWP bate com 0,0. O piloto da geometria tinha
um erro (amostras do sol 30 s cedo); refeito, a decisao nao muda. `metrics.ranking` e
`ties_with_best` feitos (o `05_avalia` usa; `dm_vs_melhor.csv` identico). Proximo passo de codigo: a chamada unica do aplicativo e os 3 pilotos que passaram (varias NWP, `issue_hour`, faixas). Revisao geral do plano:
`docs/projeto/REVISAO_GERAL_2026-10-11.md`. **Depois (11/10, noite):** `DayAhead(issue_hour=...)` (piloto F2(d):
emitida dentro do dia, alvo = horas de `issue_hour` a 23 h; 0 = benchmark, v2 congelada continua identica) e
`metrics.band_scores`/`quantile_loss` (F2(c): CRPS, cobertura e largura por par simetrico); o `piloto_quantis avalia`
usa a biblioteca e o `resumo.json` sai identico byte a byte nas 14 fontes. A CI (`qualidade`) falhou nos tres pushes de 11/10 (`ce3ac70`, `2937238`, `250c43c`)
por ruff (linhas > 110 e formato): consertado; rodar `ruff check src tests && ruff format --check src tests` antes de
cada commit (o mypy so roda na CI). `gh` instalado (winget, `C:\Program Files\GitHub CLI`, logado como JoaoCarlos134). **Chamada unica do
aplicativo feita (11/10):** `prosumer.analyze(series, site=None, test_days=28, issue_hour=0) -> Report` (qualidade,
checagem de previsao com as ingenuas e a MEDIANA delas como saida, por resolucao, notas e a lista `pending` do que
falta; `to_dict`/`to_markdown`). No consumo das casas reproduz as linhas `persist_24h`, `semanal_168h` e `media_7d`
do `metricas.csv` (teste com dados reais, tolerancia 1e-12). Cada modulo novo (io, forecast, diagnostico, economia)
entra como secao do `Report`. `DayAhead` aceita datas com fuso. **`prosumer.io.open_meteo` feito (11/10):** `fetch_previous_runs` (varias NWP,
`previous_dayN`, pedido em UTC e convertido, stdlib + `truststore` opcional, extra `net`), `coverage`, `wide` (por modelo
+ media e espalhamento). Reproduz a conversao do `comum.exog_previsao` hora a hora (teste sobre o arquivo salvo); ao
vivo o GHI bate exato com o download do benchmark e a temperatura difere 0,1-0,2 C (o arquivo da Open-Meteo foi
revisto: guardar o arquivo baixado de todo resultado publicado). `analyze(weather=...)`: secao de cobertura por modelo e,
na geracao, `weather_linear` (regime C, y = a + b x GHI medio previsto, horas de sol antes do teste), todas as linhas
nas mesmas horas; nas usinas (teste do benchmark, 6 NWP) +0,370 Cascavel e +0,247 Curitiba (benchmark, IFS so,
juntas: linear_fisico +0,312, LightGBM +0,330). **mypy roda aqui:** o `.venv` tem o mypy 2.4.0 puro
(`uv pip install --reinstall --no-binary mypy mypy==2.4.0`; o compilado e bloqueado); `.venv/Scripts/python.exe -m mypy`.
CI: `upload-artifact@v6` (Node 24). **Modulo `prosumer.forecast` feito (11/10, tarde):** `ModelCard` (licenca,
CPU/GPU, envia dados?, regimes), interface `fit(series, cutoff, covariates)`/`predict(windows)` e `rolling_forecast`
(origem movel: corta a serie no inicio de cada dobra). `Naive`, `LightGBM` (porte exato do 02_referencias: mesmas
features, codigos de serie, ordem das linhas e parametros) e adaptadores `Chronos2`, `TiRex2`, `Toto2`
(`forecast.foundation`, pacotes importados so no uso). **E3 forte:** o LightGBM da biblioteca REFAZ as previsoes
gravadas nas 9 combinacoes caso/regime com diferenca <= 3,5e-18 (`tests/test_forecast_parity.py`; 2 rapidas por
padrao, `PROSUMER_FULL=1` para as 9, ~3 min). Fundacionais: 3 janelas conferidas (TiRex-2 A/C, Toto-22m, Chronos-2 A
~1e-6; Chronos-2 C 1e-3); a conferencia completa (`scripts/confere_biblioteca.py`, saida
`resultados/conferencia_biblioteca.json`) esta na fila da noite de 11/10, AGENDADA no Agendador de Tarefas do
Windows (`prosumer_fila_noite`, 23:00, MODO_TESTE=1; apagar a tarefa depois). `analyze(models=[...])`: modelo de
historico vira linha A e entra na mediana; modelo com covariaveis vira linha C (precisa de `weather`); fundacionais
com 1024 h. Casas (consumo, 92 dias): LightGBM +0,199, mediana +0,145 -> +0,190. O extra `lightgbm` inclui o
scikit-learn (o LGBMRegressor exige). Licencas conferidas em 11/10 (cartoes do HF e repositorios): TiRex-2, Toto-2.0 e Chronos-2 sao Apache-2.0
nos pesos e no codigo, uso comercial permitido (o TiRex-2 traz NOTICE e um INTENDED_USE que exclui usos de alto risco do
AI Act, sem mudar a licenca). **Faixas (11/10, tarde):** `LightGBMQuantile` (um LightGBM por nivel; refaz o piloto F2(c) com dif 0,0 em
casas_prod A e usinas C), `EmpiricalQuantiles` (referencia: quantis do mesmo horario nos 14 dias; = a do piloto ate
1e-15), quantis no `Chronos2` (= piloto ate 2e-6; o ponto e o nivel 0,5) e no `TiRex2`; `rolling_quantiles` (um ajuste
serve ponto e faixa); secao `bands` no `analyze` (cobertura 80/60, largura, CRPS e skill contra a empirica nas mesmas
horas, `calibrated` = +-5 pontos, nota quando nao calibra). Casas, 92 dias: consumo calibrado (0,771/0,573, CRPS
+0,082), FV estreita (0,618/0,423) - como no piloto. A diferenca de 1e-3 do Chronos-2 no C e do ambiente antigo do
benchmark (o piloto, ambiente de hoje, bate a 2e-6). A fila das 23:00 (tarefa agendada, acorda o PC) confere tambem
os quantis do Chronos-2 e do LightGBM. **Calibracao conformal causal das faixas (11/10, noite): PASSA** (piloto
`piloto_conformal.py` sobre os quantis gravados, ~20 s; detalhes em `docs/projeto/PILOTOS_F1_F2.md`, F2(c')): um
deslocamento por nivel, quantil a de (y - q_a)/largura de 80% nos 28 dias anteriores, so nas horas de producao (sol nas
usinas, perfil de ANTES do teste na FV das casas; sem isso a noite enche a calibracao de zeros); 10 de 11 fontes
calibradas contra 7 de 11 brutas, inclusive as 4 que falhavam (LightGBM FV 0,651 -> 0,814; C 0,741 -> 0,810;
Chronos-2 C largo demais 0,837/0,654 -> 0,804/0,605); CQR por par fica em 9. Na biblioteca:
`postprocessing.conformal_quantiles` (= piloto, dif 0,0) e linha `<modelo>+conformal` na secao `bands` do `analyze`
(28 dias de previsoes antes do teste). Casas 92 dias: FV 0,618/0,423 -> 0,783/0,593, calibrada. **Noite de 11/10 (agentes em
worktrees, juntados em `main`):** `prosumer.quality.clock_offset`/`clock_notes` (relogio da geracao pelo sol: perfil medio
x ceu claro em 17 orientacoes, por serie e por mes, `confident` quando a maioria dos dias concorda; secao `clock` do
`analyze` com `site`); `prosumer.io.nasa_power` (POWER horario, pedido em UTC, -999 -> NaN, regime B) e
`data.dingle_houses()` (figshare CC0 com MD5 e cache em `$PROSUMER_DATA` ou `~/.cache/prosumer`, ou o parquet do
benchmark; H1 baixada bate com `casas_horario.parquet` com dif 0,0); Fronius/medidores NAO feitos (nao ha amostra do
formato bruto aqui). **ACHADO a declarar (benchmark):** o GHI da NASA de Curitiba (`ghi_horario` e, derivados,
`poa_estimada`/`temp_ar_horaria`, regime B e B-curto) esta **1 h atrasado**: o script de Curitiba reusou o deslocamento
de -55 min de Cascavel, mas Curitiba esta noutra faixa de hora solar local (LST = UTC-3, Cascavel UTC-4).
`clock_offset` da +1 h confiante em TODOS os meses de 2021-2026; Cascavel 0. A geracao de Curitiba sai ambigua (0 ou
+1 conforme o mes; geometria desconhecida). Confirmado por fora do sol: o GHI da NASA de Curitiba casa com a
previsao da Open-Meteo 1 h ANTES (corr 0,966 x 0,921 em L=0; Cascavel 0,968 em L=0), e a previsao da Open-Meteo da
0 h no `clock_offset` nas duas usinas. **Mas corrigir nao melhora o modelo** (`piloto_curitiba_hora.py`, LightGBM,
saidas em `resultados/pilotos/`): NASA adiantada 1 h no B, Curitiba +0,471 -> +0,440; so o ceu claro atrasado 1 h no
B, +0,471 -> +0,469; previsao + ceu claro atrasados 1 h no C, +0,326 -> +0,313. Leitura: o relogio da geracao de
Curitiba nao e um +1 h limpo (talvez rotulo deslocado de fracao de hora); os numeros publicados ficam, o atraso
do clima da NASA de Curitiba e DECLARADO no texto. **Decidido 12/10: nao refazer** (motivo abaixo).
**Relogio por nuvens (12/10):** `prosumer.quality.clock_offset_weather` (+ `clock_weather_notes`, secao
`clock_weather` do `analyze` quando ha `weather`): correlacao das anomalias horarias (serie menos o perfil do mes)
da geracao e do GHI, pico refinado por parabola entre passos, IC 90% por reamostragem de dias; mede fracao de hora e
ignora a orientacao do telhado (os pontos cegos do `clock_offset`). Nas usinas: a GERACAO de Curitiba tambem esta
atrasada e quase compensa a NASA: -0,16 h da NASA do B, +0,45 h da previsao do C (Cascavel -0,11 e -0,36). Toda
correcao de hora inteira afasta (por isso os dois pilotos pioraram); o conserto real seria reagregar Curitiba dos
5 min privados com deslocamento fracionario e refazer as usinas nos tres regimes: NAO vale. Paragrafo declarado em
`experimentos/testes_previsao/LEIA-ME.md` secao 7.
**E2 FECHADA, versao 0.1.0 (12/10/2026, tag `v0.1.0`).** Entraram por ultimo: `io.fronius` (`read_solarweb`,
`read_solarweb_raw`, `canonical`/`ALIASES`; formato dos exportadores antigos do `legado`: xlsx por ano, linha 1
nomes `Energia | <aparelho>`, linha 2 unidades, 5 min em Wh, `n/a`, anos sobrepostos; regra 11/12 por hora;
`site=` zera a noite; extra `fronius` = openpyxl) e `io.meter.read_table` (CSV/Excel de medidor ou estacao:
`interval`, `cumulative` com reset detectado, `power`; `;` e virgula decimal). **Rotulo do Fronius NAO confirmado**
(`label="start"` como o benchmark; conferir com `clock_offset`/`clock_offset_weather` no primeiro arquivo real; so
os nomes em portugues vieram de arquivo real). `analyze`: linha `median_corrected` no consumo (14 dias antes do
teste) mas a SAIDA continua a mediana: piloto `piloto_vies_composicao.py` (PILOTOS_F1_F2.md) mostrou que a
correcao so ajuda a mediana de ~40 modelos (+0,194 -> +0,209) e piora as pequenas (ingenuas +0,145 -> +0,113;
+LightGBM +0,192 -> +0,175). README reescrito para a 0.1. Testes: 461 passam, 10 pulados. Proximo: E4 (diagnostico,
embarcado).
**E4 comecou (12/10/2026): `prosumer.diagnostics` feito.** So com energia horaria CA + local: dias claros pela propria
serie, orientacao do telhado (varias passadas, nivel entre degraus dividido), indice diario de dia claro, retas por
trecho (DP + BIC x3), notas com regra de confianca (R2 < 0,85 ou inclinacao no limite: degraus "incertos", sem
tendencia/perda); secao `diagnostics` do `analyze(site=, kwp=)`. Piloto `piloto_diagnostico.py --biblioteca`
(PILOTOS_F1_F2.md): **4 de 5** eventos da analise de 5 min (perde a reconfiguracao de Curitiba jun/2025, que o fator 2
acha a custo de 8 alarmes falsos nas casas); fator escolhido NESTAS usinas, declarado. Conserto:
`physics.fit_orientation` buscava so azimutes 90-270 (perdia telhado virado ao norte). **Revisor pos-trabalho**
(`.claude/agents/work-reviewer.md`, pedido do usuario): rodar apos cada etapa; a 1a revisao achou 2 quebras (serie toda
zero, inversor que morre) e um portao reduzido depois da rodada - consertados e declarados. **Embarcado juntado (12/10):** `prosumer.embedded`
(`day_ahead_features` = tabela do benchmark, `Linear`/`Trees` de sklearn e LightGBM, `to_c` = cabecalho C com
atributos, buracos, `forecast_day` e blocos de tarifa; so numpy); estudo `docs/projeto/ESTUDO_EMBARCADO.md`, piloto
`piloto_embarcado.py` (consumo das casas, A): Ridge 92 B, floresta 10x8 ~30 KB, LightGBM 100x15 ~17 KB por casa,
todos EMPATAM com o melhor e com os cheios (o LightGBM pequeno e 1o pontual, p 0,72); C == Python (LightGBM: 1 h
de 13.920 com 0,026 kWh, float32 x float64, criterio relaxado depois e declarado). Sem compilador e .exe local
bloqueado: o C e conferido via `zig cc` -> WebAssembly -> Node. emlearn diverge do sklearn (4-42 h): rota propria.
No `.venv`: importar `lightgbm` ANTES de `sklearn.ensemble` (senao o ajuste do LightGBM quebra o processo). A
revisao achou e foi consertado: floresta sem imputador mandava todo NaN para a esquerda (ate 0,45 kWh). Falta no diagnostico: sujeira x sombra x string (5 min/CC).
**Embarcado, redes e geracao (12/10, tarde; ESTUDO_EMBARCADO secao 8):** `embedded.SparseTSF` e `embedded.CycleNet`
(arrays numpy, `from_torch` sem importar torch, cabecalho C com o preenchimento causal e a normalizacao por janela do
benchmark). Piloto `piloto_embarcado_redes.py` (gera no `previsao_gpu`, avalia no `.venv`), portao commitado antes:
as 6 combinacoes (2 redes x 3 casos) PASSAM; C = torch ate 2,5e-6 kWh; SparseTSF 128 B, CycleNet ~16-17 KB por serie;
empatam com o melhor so o CycleNet na FV das casas (p 0,12). Retreino em CPU (5 threads, como o 04) = gravado em
CycleNet casas_prod/usinas (0,0); CycleNet casas_cons NAO e deterministico em CPU entre rodadas (ate 0,035 kWh, skill
igual a 4 casas); SparseTSF (gravado em GPU) ate 4e-4. Arvores na geracao (`piloto_embarcado.py casas_prod|usinas`):
passam todas menos a RF 50x10 na FV das casas (C ponta a ponta fora da tolerancia em 1 hora, 6,6e-4 kWh).
**Previsao dos proximos dias e site de exemplo (12/10, noite):** `prosumer.outlook` (`forecast_ahead`, 1-35 dias,
hora e dia; geracao = potencia efetiva e telhado aprendidos nos dias claros x POA da previsao do tempo, puxada para o
esperado da estacao conforme a antecedencia cresce (`TRUST`, PROVISORIO ate o piloto `piloto_horizonte.py`); consumo
= perfil das ultimas 4 semanas; `best_windows` para cargas pesadas); `io.open_meteo.fetch_forecast` (API ao vivo;
alcance medido: IFS/GFS ~15-16 dias, GEM 10,5, ICON 8, CMA 5,5, Meteo-France 4,75); `io.geocode` (Nominatim
para enderecos; Open-Meteo so nomes de lugar), `round_site`, `timezone_at`. **Meteo-France ao vivo da GHI
impossivel no 4o dia** (2.750 W/m2 em Cascavel): modelo-dia com GHI > 1,2 x ceu claro + 50 e descartado, com nota.
Site cru em `examples/site_local/` (stdlib `http.server`, 5 passos = 5 chamadas da biblioteca). **Revisao (12/10): o
metodo do `outlook` entrou SEM piloto** (contra a regra): nao comparado ao regime C do benchmark no lead 1, telhado
ajustado por padrao apesar do F2(b), regra do consumo fora das referencias; declarado no docstring e em toda saida
ate o `piloto_horizonte.py` medir. **Piloto do horizonte (12/10, noite) PASSA** (G1-G4): o tempo bate a
climatologia no total do dia nos leads 1-7 nas duas usinas (skill ~+0,49 -> ~+0,20); leads 8-15 (rodadas unicas,
abr-mai/2026) sem skill: o tempo NAO e usado alem do lead 7. `TRUST` = a_k medidos (1,08 ... 0,79), `SKILL` por lead
da o rotulo (alta 1-3, media 4-6, baixa 7). **Revisao do piloto:** o a_k > 1 dos leads 1-3 NAO se confirmou no
teste: `TRUST` limitado a 1 (post hoc, declarado); o `outlook` agora calcula dias claros, kW_eff e climatologia
como o piloto (diferencas restantes declaradas no docstring). No lead 1 empata com o LightGBM C (+0,321 x +0,330, p 0,73), abaixo da
mediana (+0,367). Consumo: perfil dia util/fim de semana das ultimas 4 semanas (+0,234 por hora contra `persist`).
Arquivo da Meteo-France so tem leads 1-3; IFS leads 6-7 do arquivo com GHI impossivel nas pontas do dia (filtro). Consertados: rotulo do dia pelas horas de sol (nao pela melhor hora), 1o dia
inteiro coberto pelo clima, modelo com GHI impossivel sai ate o fim, janelas com hora sem previsao, notas para
recuos silenciosos, atribuicoes OSM/Open-Meteo na pagina. Agentes construtores
`.claude/agents/library-builder.md` e `pilot-runner.md` (pedido do usuario).
**E6 comecou (12/10/2026): `prosumer.economics`.** Nucleo internacional: `Tariff` (tarifa como dado: plana ou
blocos por hora, dia util x fim de semana/feriado, hora dividida entre blocos, preco de exportacao, fixo mensal,
moeda; mesma convencao hora -> bloco do `metrics.by_blocks`), `flows` (importacao/exportacao HORA A HORA: o medidor
real compensa instante a instante, declarado), `bill` (mes calendario; `net_metering` com creditos em kWh FIFO e
validade opcional, `net_billing`, `self_consumption`; hora invalida fica fora, com `coverage`) e `cheapest_windows`
(ordena as janelas de cada dia de um `Outlook` para uma carga de `hours` h x `kw` kW pelo custo esperado: rede x
preco + FV usada x o que ela valeria; no net metering 1:1 com preco plano e consumidor importador liquido
o sol nao importa, so o preco; janela com hora desconhecida ou nao consecutiva nao e candidata). Camada brasileira
`economics.brazil`: tarifa cheia (TUSD+TE+bandeira)/(1-ICMS-PIS/COFINS), bandeira por mes (so na energia faturada,
Lei 14.300 art. 19), custo de disponibilidade 30/30/50/100 kWh (REN 1.000 art. 291; branca pela convencional, art.
290 par. 4), postos da branca e feriados (REN 1.000 art. 2 XXXVIII, 20/11 pela REN 1.101/2024), SCEE do grupo B
pela REN 1.000 art. 655-I (compensa ate o piso; para GD II a lei art. 16 par. 1 diz outra coisa: so ha piso se o
consumo medido for menor que o minimo -> parametro `gd2_minimum`, padrao "ren_655I", o que as distribuidoras
aplicam; "law_16_par1" a outra leitura), GD I ate 2045 (lei art. 26; REN 655-O: pedido ate 07/01/2023), GD
II com 15-90% do Fio B 2023-2028 (lei art. 27) e, de 2029, LEITURA parametrizada `after_2028` ("tusd" = TUSD
inteira, padrao DECIDIDO pelo usuario em 12/10; "fio_b" = 100% do Fio B), creditos de 60 meses (lei art. 13;
"usavel ate m+59" e leitura), impostos na energia compensada como LEITURAS parametrizadas:
`pis_cofins_exempt_compensated` (Lei 13.169 art. 8), `icms_exempt_compensated` "all"/"te_only"/"none"
(Convenio ICMS 16/2015 caput x cl. 1 par. 1 II; isencao do PR entre 7/2022 e 12/2023, teto de 48 meses do par. 3
revogado em 29/12/2023, NAO conferida), `icms_on_charge` (padrao sim) e `pis_cofins_on_charge` (padrao nao).
ICMS e PIS/COFINS sao entradas do usuario, sem tabela por estado (decisao de 12/10). Em aberto no docstring:
"por dentro" x STF Tema 69 (~2,4%), LC 194/2022, rampa por ano civil x processo tarifario, TUSD_FioB = art. 27?,
ponta da Copel. Fontes conferidas em 12/10 (planalto, REN 1.000 compilada via copia da Cemig: o
site da ANEEL da 403 a script). `io.aneel` (porta do `baixa_tarifas_aneel.py`; API CKAN com getter injetavel;
licenca **ODbL** declarada nos metadados: atribuicao e share-alike se redistribuir base derivada): ao vivo, com
`subgroups=("B1", "B3")`, refaz as 160 linhas do `copel_tarifas_historico.csv` (o padrao, so B1, da 80).
Distribuidoras testadas com um recorte ao vivo de 12/10 (`tests/fixtures/aneel_distributors.json`, ODbL): Copel,
Cemig (`CEMIG-D`), Enel SP (`ELETROPAULO`) e Light (`LIGHT SESA`); sem fatura real delas para conferir. **Conferencia do LEIA-ME:** Cascavel 2018, media dos 12 meses do
preco diario = **0,80622 R$/kWh** (legado 0,8062), dos CSV do legado e tambem dos dados baixados agora. E
REGRESSAO DO PORTE, nao validacao independente (a fatura real de 2018 deu 0,8457). NAO feito:
COSIP (vem da fatura), branca COM geracao (rateio por posto pela TE Energia), grupo A, tarifa social, reforma
tributaria (LC 214/2025) (a secao no `analyze` entrou em 13/10, ver abaixo). Revisao independente de `b8bcea6` ("pronto com consertos"): os 13 achados consertados em seguida (os itens
11-13 da revisao, so de texto, foram juntados num). Revisao de acompanhamento (13/10): notas do `TariffBook`
vazavam para contas seguintes e o PIS/COFINS da cobranca da GD II contava duas vezes com o compensado nao
isento; consertados com teste. **Decisao do usuario (13/10): ICMS padrao `icms_exempt_compensated="all"`**
(isencao total do Convenio 16/2015; "te_only" e "none" ficam como opcoes).
**Economia no `analyze` e no site (13/10, escolha do usuario: "economia no analyze, depois branca com FV"; so a
1a parte feita).** `economics.Pricing` = como a casa paga: `economics.Plan(tariff, scheme, credit_months,
initial_credit)` (nucleo; um `Tariff` solto vira `Plan` com net metering) ou `brazil.Setup(book, connection, gd,
connected, requested, modality, peak_start, ..., cosip, assume_bandeira)` (mesmos nomes e padroes do
`brazil.bill`: `after_2028="tusd"`, `gd2_minimum="ren_655I"`, `icms_exempt_compensated="all"`).
`brazil.TariffBook.from_aneel(distribuidora, icms=, pis_cofins=, fio_b_years=, get=)`: livro numa chamada (tarifas
B1, bandeiras, Fio B dos anos pedidos), proveniencia ANEEL ODbL + "ICMS e PIS/COFINS digitados pelo usuario" (sem
padrao, decisao de 12/10). `analyze(..., economics=, consumption=, generation=)`: secao `Report.economics`
(`EconomicsSection`: conta mensal, por bloco no horario, `totals` com `mean_month` = media dos meses COMPLETOS =
conta mensal esperada; mes completo = toda hora do mes civil medida, entao serie que comeca no dia 20 nao conta;
com FV, `without_pv` e `savings`), notas da conta, tarifa no `Report.provenance` (papel "tariff"); serie de geracao
sozinha, tarifa sem vigencia nas datas ou branca com FV: secao fica de fora com nota. `PENDING["economics"]` diz o
que falta mesmo com a secao (branca com FV, COSIP da fatura, grupo A, reforma tributaria). `economics.bill` (nucleo)
ganhou `without_pv` e `savings`; `Bill.totals()`. `economics.windows_by_cost(pricing, generation=/consumption=
outlook, hours, kw)`: `cheapest_windows` mes a mes com a tarifa de cada mes (bandeira e vigencia), regra de
exportacao do `Pricing` (Brasil: valor do credito, ranqueado como net billing), rotulo de confianca do dia, notas em
`attrs["notes"]` (mes sem bandeira publicada usa a ultima, com nota). Site de exemplo: campos opcionais de preco
(plano, horario de ponta simples com fim de semana fora de ponta, exportacao e esquema, fixo; Brasil: Copel, Cemig,
Enel SP, Light ao vivo pela ANEEL, ICMS e PIS/COFINS obrigatorios so nesse caso, placeholder "e.g. 19"/"e.g. 9.25",
erro claro sem internet, atribuicao ANEEL ODbL na pagina); passos 6 (`windows_by_cost`, ao lado das melhores horas)
e 7 (`Pricing.bill(...).totals()`, so com arquivo de consumo). Testes sem rede: `tests/aneel_fake.py` (FakeCKAN e a
fixture), `tests/test_economics_app.py`, `tests/test_example_site.py`. Revisao independente ("pronto com consertos"),
consertada com teste para cada: (F1) PV GD II no site so buscava o Fio B dos anos da previsao, mas o arquivo de
componentes de um ano comeca no reajuste (Copel 24/6): agora busca {ano-1, ano}, e `from_aneel` tolera so o
ULTIMO ano ainda nao publicado (nota em `book.notes`); (F2, pre-existente) `analyze` quebrava ("Reference with
zero error") numa serie que se repete exatamente (carga constante): agora pula so a checagem de previsao com nota
("repeats exactly ... a stuck meter?") e mantem as outras secoes; (F3) `Setup.bill` usa a ultima bandeira nos
meses FINAIS sem bandeira publicada (nota), buraco no meio continua erro; (F4) site: virgula decimal em todos os
numeros, horario de ponta so em horas inteiras com erro claro; (F5) `mean_month` sem mes completo sai "n/a".
**Fila da noite de 11/10 (22:11-23:2x, tarefa agendada apagada depois): CONFERENCIA E3 COMPLETA.** LightGBM e LightGBM
quantilico 11/11 testes (9 combinacoes); TiRex-2 (7), Toto-2.0-313m (3), Toto-2.0-22m (3) e Chronos-2 (7): previsoes
iguais as gravadas ate <= 8e-6 e skill IDENTICO a 6 casas em todas (Chronos-2 C: 1e-3 de dif maxima, skill igual);
quantis do Chronos-2 = piloto com dif 0,0 nos 4. `resultados/conferencia_biblioteca.json`, 24 entradas, nenhum erro.
As rodadas v1 dos fundacionais em casas_prod A (Chronos-2, Chronos-Bolt-small, Moirai-2.0-small, TTM-r2, TiRex,
TimesFM-2.5 e o Ensemble) gravaram as 20 casas, inclusive as 10 sem FV: o 05_avalia so avalia as 10, nenhum numero
muda; a conferencia compara nas comuns e anota `series_extra_gravada`.
**Proveniencia (12/10, madrugada; agente em worktree, juntado):** `prosumer.provenance` (`Provenance`, `attach`, `of`),
campo opcional `EnergySeries.provenance`, preenchido por `data.dingle_houses` (CC0 + citacao), pelos sinteticos e pelos
leitores (`attrs["provenance"]` em `open_meteo`/`nasa_power`); secao "Data sources and licences" no `Report`, com notas
para licenca desconhecida, uso nao comercial e modelo que envia dados. Conferido: dados da Open-Meteo CC BY 4.0, mas a
**API gratuita e so para uso nao comercial** (< 10 mil chamadas/dia; https://open-meteo.com/en/terms) - pesa no
aplicativo se ele for comercial; NASA POWER sem licenca propria, CC0 pela regra geral da NASA, pede citacao e aviso de
publicacao. Testes: 355 passam, 10 pulados. Modo teste: `scripts/modo_teste.ps1` (`MODO_TESTE=1` na fila da noite).

Descartado SO com evidencia (testado): escolher "o melhor modelo" (piora/instavel) e correcao de vies na geracao
solar (piora ate -0,10); TimesNet so no A porque ignora o clima. Nada mais sai sem estudo + piloto (etapa A).
Ainda valem da revisao: `02b_classicos.prepara` interpola a serie inteira antes das dobras (nenhuma origem
afetada hoje; a biblioteca nao copia isso); LightGBM nao e bit a bit reprodutivel entre maquinas (<= 0,0006);
redes em duas versoes de torch (2.11 e 2.14.1).
**Revisao dos scripts do benchmark (11/10/2026, so leitura + checagens sobre as previsoes gravadas; nada mudou nos
numeros).** Conferido e OK: interpolacao causal no `comum.janelas`; exogenas sem NaN em todas as janelas de B/C;
series sem salto de tempo; `normaliza_por_treino`; correcao de vies causal (07); regra fixa do ensemble; formula do
DM (HLN, Newey-West) e Holm; todos os modelos avaliados nas MESMAS horas em cada caso/regime (excecao: as 3
referencias ingenuas das usinas A, 8.800-8.933 de 8.940 horas, por falta de defasagem). Achados a declarar:
(1) as redes do NeuralForecast (04, `df_nf`) recebem as horas faltantes como 0 (com `available_mask`), enquanto
todas as outras familias recebem interpolacao causal: 49 de 598 janelas de teste das usinas, 199 horas, todas de sol
(nas casas nenhuma). Medido sobre as previsoes: sem penalidade sistematica (o skill nesses dias sobe em uns
modelos e desce em outros); corrigir so se as redes do NF forem refeitas por outro motivo. (2) A parada antecipada
das redes proprias e multivariadas (`redes_proprias`) valida em 10% de janelas SORTEADAS que se sobrepoem as de
treino (a cada 6 h, 192 h de comprimento): validacao fraca, sem vazamento do teste; o NF usa os ultimos 30 dias. A
biblioteca deve usar validacao temporal. (3) A mascara de horas da FV das casas (05) sai do perfil medio do proprio
periodo de teste: igual para todos, nao e entrada de modelo. (4) O 03 pula modelo so pelo `tempos_fundacionais.json`
(o 04 confere tambem o parquet). (5) O portao dos pilotos e DM sem Holm (de proposito, mais permissivo); o
benchmark usa Holm. Testes: auditoria 4/4, biblioteca 313/313 (sem o de propriedade do hypothesis). Total do plano: ~759 h (~12 meses, ate out/2027), com o
aplicativo (o TCC) no fim.

Cuidados: o exportador privado (`Projeto_IA/biblioteca_tcc/scripts/exporta_repo_prossumidor.py`) copia
arquivos antigos por cima dos novos — nao rodar sem antes comparar; o repositorio e a copia principal.
No Windows, editar arquivos com Python grava CRLF: o gancho `mixed-line-ending` conserta e derruba o
commit uma vez, e so adicionar de novo.

### Estado em 16/10/2026 (CPU): o que so rodava aqui

- **Clone em `1Projects/prosumer`** (renomeado); ambiente da biblioteca `~/.venvs/prosumer` (extras dev, plots,
  lightgbm, fronius, net); `~/.venvs/classicos` criado do `classicos.txt`. O `origin` ainda aponta para a URL
  antiga `prossumidor` (redireciona; trocar com `git remote set-url origin https://github.com/JoaoCarlos134/prosumer.git`).
  O exportador ja aponta para `1Projects/prosumer`. Aqui roda tudo: hypothesis e mypy sem contorno.
- **Suite:** tudo passa menos `test_forecast_parity[usinas-C]` (LightGBM): previsoes diferem ate 0,0046 kWh SO na
  1a dobra (ago-set/2025), igual com 1 ou 12 threads e tambem no ambiente `previsao`; RMSE relativo 6e-6. E
  diferenca de ponto flutuante ENTRE MAQUINAS (a CI nao instala o lightgbm, entao o teste so rodou na maquina com GPU). Em
  `usinas|A` (fora do teste rapido) chega a 0,105 kWh na 1a dobra. Decidir: tolerancia por maquina ou checar o skill.
- **F2(c) FlowState (faixas): bruto NAO passa, conformal PASSA nos 3 casos.** Bruto (`piloto_quantis.py`): CRPS melhor
  que a referencia de 14 dias (skill +0,069 usinas, +0,128 FV casas, +0,052 consumo) mas faixas estreitas (cobertura
  80% = 0,61/0,61/0,54). Com `piloto_conformal.py` (FlowState acrescentado; as 11 fontes antigas sairam identicas), forma
  da biblioteca (nivel, 28 dias): cobertura 0,806/0,617 usinas (skill +0,091), 0,818/0,627 FV casas (+0,125),
  0,806/0,608 consumo (+0,071). ~4-12 min por caso em CPU. Candidato a adaptador `forecast.FlowState` (so com
  granite-tsfm; Apache-2.0? conferir antes).
- **Leitor Fronius conferido com os arquivos reais (primeira vez).** Consertado (com teste de regressao): as unidades
  reais vem entre colchetes (`[Wh]`) e NENHUM arquivo real era lido; a coluna total do sitio (`Producao fotovoltaica`,
  sem aparelho) gerava aviso em todo arquivo. Depois do conserto: 7 anos de Cascavel e 5 de Curitiba lidos; contra o
  `usinas_horario.parquet` do benchmark diferem 0,23%/0,30% das horas (crepusculo 19-20 h e horas parciais: regra de
  noite do 01_prepara_dados x `zero_at_night`), totais 39.489,6 x 39.489,1 kWh. Exportacao DIARIA do Solar.web
  (`Energia por retificador alternado`, kWh por dia) NAO e lida (outro formato). **Rotulo inicio/fim do Fronius continua
  NAO confirmado:** `clock_offset` em 5 min nao decide (poucos meses confiantes, centroides de 10-40 min dominados pela
  forma do telhado); precisa de irradiancia medida em 1-5 min.
- **`source_tz` em `io.meter.read_table` e `io.fronius.read_solarweb`** (bug: a mensagem de erro de horario de verao
  mandava passar `source_tz='UTC'`, que esses leitores nao aceitavam); campo "os horarios do arquivo estao em UTC" no
  site de exemplo.
- **Telhado de Cascavel:** `diagnostics` acha 15 graus virado a 30 (bussola) contra a ficha 13 graus / 25 a leste do
  norte: primeira conferencia contra a verdade.
- **AutoARIMA (F1 d) nao cabe aqui:** a maquina de CPU tem 15,7 GB de RAM (menos que a com GPU, onde passou de 20 GB). So o piloto
  de memoria com historico cortado (`piloto_autoarima_memoria.py historico=8760`, `LIMITE_GB` abaixo de 12) faz sentido,
  na fila da noite.
- **Fatura real** (`Projeto_IA/ia_solar/dados_brutos/cascavel/Fatura de energia.xlsx`, so na máquina de CPU, privada): resumo
  mensal 2018-2024 feito a mao. Serve para conferir `brazil.bill` contra uma conta real da Copel (piloto em curso, abaixo).
- **Site de exemplo nao funcionava com um arquivo real do Solar.web** (relato do usuario, 16/10: CSV do Fronius de
  Curitiba + "Curitiba, Paraná, Brazil", nada opcional): devolvia HTTP 200 com previsao ~30x grande demais (lia a 2a
  coluna, `Corrente CA L1` em A, como kWh). Consertado na BIBLIOTECA: `prosumer.io.auto` (`sniff`, `read_energy`,
  registro `FORMATS`): reconhece o export do Solar.web e manda ao `fronius`; noutra tabela escolhe a energia por
  NOME e UNIDADE (linha de unidades sob o cabecalho reconhecida), nunca pela posicao; ambiguo = erro com a lista.
  Exportacao diaria do Solar.web: erro claro pedindo a de 5 min. Site: usa `read_energy` (CSV ou xlsx), mostra o que
  leu e o que aprendeu (telhado, potencia efetiva: um numero absurdo denuncia coluna errada), roda o `analyze` e mostra
  o relatorio; `action` explicito no form (aberto como arquivo, o form so recarregava a pagina: o outro relato do
  usuario) e aviso de ~30 s. Conferido no Chrome com 6 meses do arquivo real (o upload do navegador e limitado a 10
  MB): previsao 18-55 kWh/dia, 6,99 kW efetivos; por HTTP com o ano inteiro: 31-53 kWh/dia, 6,69 kW. Testes:
  `tests/test_auto.py`, `test_example_site.py::test_energy_column_is_chosen_by_name_and_unit_not_position`.

- **Adaptador FlowState (ramo `flowstate-adapter`, `0355d8c`, juntado):** `forecast.FlowState(revision=None)` (pesos
  `ibm-granite/granite-timeseries-flowstate-r1` v1.0, commit 05effc6, o do benchmark; `revision="r1.1"` = versao nova
  de 18,5 M, nao testada), ponto e 9 quantis, extra `ttm` (`granite-tsfm>=0.3.9`). O ponto NAO e a mediana: o benchmark
  gravou o `prediction_outputs`, media ponderada dos quantis; a mediana daria ~0,01 a menos nos 3 casos. Por isso o
  `rolling_quantiles` usa o `point_from_quantiles` do modelo quando existe (senao o nivel 0,5). **E3: igual ao gravado
  em TODAS as janelas** (1820/920/598; dif max 0,0; `PROSUMER_FULL=1`, ~44 min). Licenca Apache-2.0 nos pesos e no
  codigo, "suitable for commercial and enterprise use" (a versao `ibm-research/flowstate` e so pesquisa, nao a usada).
  **Ambiente `~/.venvs/prosumer_tsfm`** (manter, decisao do usuario): o granite-tsfm 0.3.9 exige scikit-learn < 1.8 e o
  `prosumer` tem 1.9.1; os testes do FlowState rodam la com `PYTHONPATH=src` (no `prosumer` pulam; offline com
  `HF_HUB_OFFLINE=1`).
- **Diagnostico sem limiar escondido (ramo `diagnostics-parameters`, `7791f6a`, juntado).** Todo limiar de
  `prosumer.diagnostics` virou argumento de `diagnose` (padrao = a constante antiga); `analyze(diagnostics_options={...})`
  repassa (nome desconhecido ou fora da faixa = erro). Docstrings declaram a origem: `penalty` ESCOLHIDO nas duas usinas
  e nas 10 casas de Dingle; regra de dia claro, tamanho de trecho e `good_fit_r2` postos a mao nas usinas; o resto
  generico. Grade de inclinacao pode ir a 90 (fachada); **ajuste em 90 nao conta como "no limite"** (limite fisico, como
  0; regra mantida pelo usuario). Nota no `analyze` quando os padroes escolhidos nos nossos sitios estao em uso. Padroes
  sem mudanca (impressao digital em `tests/fixtures/diagnostics_defaults.json`; piloto identico byte a byte; o piloto
  passa a usar `diagnose(penalty=...)`). Ainda escondidos (lista do construtor): em `quality` o `MIN_AGREEMENT`, a
  mascara de 5% do pico e o IC 5-95%, e o `analyze` nao repassa os argumentos do `clock_offset`; em `outlook` o `SKILL`
  e os limiares HIGH/MEDIUM 0,40/0,25, `IMPLAUSIBLE`, `KW_EFF_DAYS`/`FALLBACK`, `MIN_MONTH_DAYS`, 0,8 x kWp, e o
  `_clear_trailing` com as constantes do diagnostico.
- **Faturas reais (`piloto_fatura.py`, ramo `piloto-fatura`, juntado; PILOTOS_F1_F2.md E6): a `economics.brazil` NAO
  reproduz as faturas da Copel de Cascavel.** 104 faturas 2018-2026 (19 sem FV, 85 GD I), so kWh e total pago (sem COSIP
  nem aliquotas). Portao (`0e971b4`): energia sem FV +-2% e total +-3% em >= 80%. Rodada do portao: tudo falha porque a
  base da ANEEL (gerada em 16/10/2026) repete cada registro e o `TariffBook` soma linhas de mesma chave: **`from_aneel`
  da hoje TUSD e TE em DOBRO** (DEFEITO ABERTO, afeta o site). Sem as duplicatas (pos-hoc): sem FV mediana -0,5%,
  17-19/19 em +-5%, so 5-7/19 em +-2%; com FV a biblioteca fica ~21% abaixo (0/85): o pago cresce ~0,21-0,39 R$ por kWh
  compensado acima do minimo, e a biblioteca poe o imposto da energia compensada DENTRO do limite do custo de
  disponibilidade ("all" e "te_only" dao a mesma conta quando o minimo limita; 2o defeito provavel). Proximo: faturas
  detalhadas (PDF) para separar COSIP, aliquotas efetivas e a regra do imposto.

#### Onde retomar (atualizado 16/10/2026 depois de juntar os tres ramos)

1. ~~Duplicatas da ANEEL~~ **consertado 16/10** em `io.aneel.search` (registros iguais a menos do `_id` ficam uma
   vez; vale para tarifas, bandeiras e componentes), teste `test_records_repeated_with_a_new_id_are_kept_once`
   (vermelho antes, verde depois). Falta: o 2o defeito (imposto na energia compensada x minimo), so com faturas
   detalhadas (PDF; nao ha nenhuma nesta maquina: pedir ao dono); ~~aliquota unica no `from_aneel`~~ **feito 16/10**
   (`icms`/`pis_cofins` aceitam `{primeiro dia: aliquota}`; teste `test_from_aneel_takes_tax_rates_that_change_by_date`);
   refazer o piloto da fatura sem o modo pos-hoc (agora sem duplicatas e com o ICMS do PR por data).
   Depois: rodar o revisor (`work-reviewer`) sobre `9d3ade0..HEAD`.
2. Decisao do usuario: tolerancia do `test_forecast_parity[usinas-C]` entre maquinas (ver acima).
3. Decisao do usuario: dividir este CLAUDE.md (~32k tokens lidos a cada sessao) em regras + estado, historico datado
   num arquivo a parte.
4. Site para mostrar a biblioteca, o que falta: geracao + consumo juntos (autoconsumo, economia), botao "dados de
   exemplo" (Dingle, CC0), um grafico SVG, upload > 10 MB pelo navegador ok (o servidor aceita; so a ferramenta de teste
   limita). AutoARIMA: piloto de memoria com historico cortado, na fila da noite (a maquina de CPU tem 15,7 GB).
5. `git remote set-url origin https://github.com/JoaoCarlos134/prosumer.git` (bloqueado para o Claude; a URL antiga
   redireciona).

#### Onde retomar (16/10/2026, fim da tarde na máquina de CPU; sessao interrompida pelo usuario)

Diretriz nova do usuario (16/10): **a previsao de GERACAO e o principal** (mais util ao usuario); consumo vale mas
interessa mais as distribuidoras; **nao sacrificar velocidade por um ganho pequeno** (fundacionais ficam opcionais:
no C das usinas LightGBM + linear dao +0,346, com TiRex-2 +0,368, os quatro +0,372). Faturas: nenhuma acessivel
agora (o 2o defeito da fatura fica parado).

Feito nesta sessao (commits `da54a53`..`13ee8a9`): limiares de `quality` e `outlook` viraram argumentos declarados
(`analyze(clock_options=, clock_weather_options=)`); piloto da fatura refeito apos o conserto da ANEEL (mesmo
veredito, NAO PASSA, so falta o defeito 2); piloto `piloto_composicao_biblioteca.py` (G-A NAO passa: com os 5
adaptadores a mediana fica a 0,01 da de 47 modelos mas nao empata com o melhor em 2 de 3; G-C PASSA: linha
`median_weather` no `analyze`; nota quando a saida e so a mediana das ingenuas); `EnergySeries.resample` e
`analyze`/`forecast_ahead` aceitam 15 min / 1 min (somam em horas, com nota); `io.pvdaq` (NREL PVDAQ, CC BY 4.0).

1. **DEFEITO ABERTO (achado com arquivo REAL, nao consertado):** `io.auto.read_energy` le o contador diario
   `E-Today (kWh)` de um export do **Growatt** como energia por intervalo: ~1.000 kWh/dia num sistema de 3 kW
   (real ~15), sem erro. Duas causas: (a) contador cumulativo nao reconhecido (detectar pelos VALORES: monotono dentro
   do dia, e pelo nome: today/daily/total/lifetime; reset da meia-noite = recomeca do zero, nao invalido); (b) o
   caminho `kind="cumulative"` do `meter.read_table` reindexa numa grade exata do relogio, e o Growatt grava com
   segundos que andam (13:32:17, 13:37:18): diferenciar as leituras consecutivas como vieram (lacuna > 1,5 passo =
   invalido). Amostra real: Kaggle `anishth/solar-power-output` (CC BY 4.0, Tamil Nadu, 3 kW, `Inverter
   Telemetry.xlsx`: Timestamp, PV Power (W), PV1 Voltage/Current, AC Power (W), Grid Voltage/Frequency, E-Today
   (kWh), temperaturas; 5 min desde 03/2026); download anonimo funciona (`curl -L
   https://www.kaggle.com/api/v1/datasets/download/anishth/solar-power-output`). Fazer: trecho real como fixture
   (atribuicao CC BY) + teste de regressao vermelho antes, verde depois.
2. **Piloto de generalidade no PVDAQ (desenhado, portao ainda NAO escrito):** sistemas com orientacao conhecida e
   qa "pass": 50 (Golden CO, 158/45, 1 min, Fronius; 2019 tem buracos, usar 2022), 1200 (MD 205/10,
   `ac_power_metered_kw`), 1201 (NJ 230/10, `ac_power_hw`), 1239 (ME 155/10, neve), 34 (Las Vegas 180/11,2,
   `ac_power_hw`), 4902 (NIST MD 180/20, 2016, 1 min), 1433 (CO 180/10, 2017). Os nomes de coluna variam por
   sistema: o `io.pvdaq` deve tirar a unidade do `Metrics` do metadata (hoje supoe W). O arquivo publico para em 2023
   (nao ha como testar o regime C: arquivo da Open-Meteo so de 2024). Perguntas: G1 orientacao ajustada x metadata
   (tilt +-10, azimute +-25 quando tilt >= 15) em >= 4 de 6; G2 `clock_offset` 0 confiante em >= 5 de 6; G3 cadeia
   fisica do `outlook` com GHI da NASA como previsao perfeita (skill diario contra a expectativa sazonal) >= o mesmo
   numero em Cascavel - 0,10. Commitar o portao antes de baixar/rodar.
3. Kaggle (pedido do usuario, ultimos 90 dias): uteis so dois reais, o Growatt acima e `christiancanillas/solar-
   energy-generation-and-weather-data` (MIT; casa com FV, consumo, injecao, compra e BATERIA, horario, UTC+8,
   02-09/2026, sem localizacao). O resto e sintetico, imagem ou nivel de rede.
4. `test_forecast_parity[usinas-C]`: NAO precisa da maquina com GPU; recomendado: tolerancia entre maquinas no
   skill/RMSE (~1e-3) e igualdade exata so na maquina que gravou (decisao do usuario pendente).
5. Rodar o `work-reviewer` sobre `9d3ade0..HEAD`; dividir o CLAUDE.md (regras + estado curto; historico a parte).

## Next steps

1. TCC passo **E2** (versao 0.1). O E1 (esqueleto, contratos, dados sinteticos, CI) esta feito e o teste de
   regressao contra `metricas.csv` tambem (07/10). O que falta do E2 esta na tabela acima.
2. **Teste ampliado (passo T, ~80 h, GPU, nov-dez/2026):** dos 99 modelos do levantamento nao
   testados, 70 nao tem codigo e 5 pedem satelite ou supercomputador; os 24 com codigo entram agora
   (mais forca para as conclusoes, nao para muda-las). Redes do NeuralForecast 3.1.9 ja instalado (9):
   TimeMixer, TimesNet, DeepAR, TimeXer, FEDformer, Autoformer, Informer, xLSTM, Time-LLM. Fundacionais (8):
   Moirai 1, MOMENT, VisionTS, Lag-Llama, FlowState (granite-tsfm: so na máquina de CPU), BuildingsBench (so
   consumo), TimesFM-3 (pesos nao comerciais: so pesquisa), TimeGPT (API paga externa: so casas, NUNCA
   usinas). Repositorios proprios (5): CycleNet, DUET, Crossformer, S-Mamba, Mamba (mamba_ssm: talvez WSL).
   Outros (2): LLMTime, TimeGrad. Mais o regime C com o ECMWF AIFS (IA) no lugar do IFS, se a Open-Meteo
   tiver arquivo historico. Depois: 07 -> 05 -> 06 e atualizar a coluna "Testado" da planilha.
   Plano completo em `docs/proposta/Plano_TCC_simples.tex` (fonte editavel do PDF).
3. Ainda aberto nos testes: ajuste fino do TTM/Chronos-2 (o `granite-tsfm` esta incompleto na maquina
   com GPU, mas **funciona na máquina de CPU** — fazer la, em CPU), previsao probabilistica (CRPS), vies de
   consumo dos fundacionais (~-20%), ceu claro das casas (localizacao agora conhecida: peninsula de Dingle, Irlanda), latencia/energia no
   Raspberry Pi 5 / ESP32 (passo E5 da proposta).
4. TFLite (feito em 05/10/2026 na máquina de CPU, `legado/ia_solar/base_modelagem/referencia/verifica_tflite.py`):
   os 32 `.tflite` em `legado/ia_solar/base_modelagem/embarcado/` foram recarregados do disco e todos
   reproduzem o R2 original (`verificacao_tflite.csv`). O `.tflite` guarda so a rede: imputacao,
   escala e desnormalizacao foram reconstruidas e salvas em
   `embarcado/preprocessamento_<usina>_<conjunto>.json` — um dispositivo precisa do arquivo + JSON.
   A latencia x86 (~2,5 us float, ~11 us int8) e overhead de chamada Python, nao custo de rede.
5. Lacunas conhecidas do projeto: geometria do telhado de Curitiba desconhecida (travam os artigos A e
   B); artigos A e B sem bibliografia.

# Parte 2: diário de 19/10 a 07/12/2026

Movido VERBATIM do `CLAUDE.md` em 11/12/2026 (as seções "Where to continue" antigas), quando o `CLAUDE.md`
ficou só com a mais recente. O plano vigente é o README, "Versions and roadmap".

## Where to continue (2026-12-07)

The daily ensemble collection (P3's data) left the compute server: it runs on GitHub Actions in the public repo
`JoaoCarlos134/prosumer-ensembles` (02:30 UTC + 06:17 safety run, a 12:00 check that opens an issue). Why and what
was rejected: `vm/FILA.md` section 0. P3 counts only on-time nights (addendum of 07/12 to its gate). The preliminary
look there first scored against ECMWF IFS by mistake (the archive without `models=era5`); corrected the same day.

## Where to continue (2026-11-16)

The user got access to a compute server (details in `CLAUDE.local.md`). The review of every test so far and the ordered
plan of heavy runs for it: `docs/projeto/REVISAO_TESTES_2026-11-16.md`. Main finding: no number has been checked on
a test period that did not help choose something (all post-v2 choices used the same test), so the most valuable
run is V1 (a fresh plant test period 06-11/2026). Never name the server, its host or its users in a tracked file.
Before any run on it: gate committed first, as always.

Later on 16/11: the 5-min Solar.web exports of both plants for 01/01-15/11/2026 arrived and are stored with the
older private raw exports (`CLAUDE.local.md`; the file names carry the owners' names: never in the repo); the
owners allowed all data on the server. V1 is unblocked (extend
`usinas_horario.parquet` with `01_prepara_dados.py` first). Added to the plan (sections 7-9): a local database
(SQLite: measurements, every issued forecast, per-site parameters, events the person marks, load plans) so a
long-term user gets site-learnt trust/skill, calibrated bands and bias correction, shrunk to the defaults while data
are few; V11, a causal replay that simulates months of use and measures the learning curve (gate drafted); and the
public data found (BR-PVGen: 51 Brazilian plants with POA, the best one; Ausgrid 300 PV homes, CC BY; GoiEner;
EDS-lab PV collection with tilt/azimuth; ERA5 and the Historical Forecast API; INMET/SONDA). Feature done the same
day: `outlook.look_back` / `Result.past` and the Next days page's "last 7 days" charts (`2f28e32`); the exe needs
`prosumer_site.cmd rebuild`, and the pages were not checked in a browser yet.

## Where to continue (2026-10-28)

On 28/10 on the CPU machine: merged both cloud branches into `main` (`claude/optimistic-lamport-b8s8u1` of 26/10 and
`claude/quirky-thompson-4mgg6s` of 28/10, both from `4b8bc3a`, beside the unpushed `d8454a1`). Conflicts: `app.run`
passes `issue_hour` and then rewords the notes for people (both kept); the suns: kept 28/10's
`components/Sun.tsx` (disc pulse by hand; logo rays still), removed 26/10's `Spin.tsx` (its reduced-motion check
moved into `Sun`). Library suite and `webapp/tests` green; exe rebuilt (`dist/prosumer`, 327 MB) and started.
PyInstaller could not delete the old `dist/prosumer` (the sync client's lock): delete it by hand, then build again.
Next: the user looks at the pane in the browser.

### 2026-10-26, cloud (kept for the record)

Done in the cloud on 26/10 (branch `claude/optimistic-lamport-b8s8u1`, restarted from `main` after the merge):
the suns of the logo, the landing drawing and the loader turn about their centre (`Spin.tsx`, replaced on 28/10
by `Sun.tsx`; the rays orbited a point off the sun; SMIL barely moved in Chrome there); the Inputs pane opens over
the whole screen with a slide (landing "add your files", the pane's maximise button), with a site map ("use my
location"), time-zone suggestions, a preview of each dropped file (`/api/peek` -> new `prosumer.app.peek`) and
the new request fields `weeks`, `issue_hour`, `price.credit` (library + tests + docs). What the library can do
that the pane still does not offer: `webapp/README.md` "2026-10-26 (cloud)". Next: rebuild the exe on the CPU machine
(`prosumer_site.cmd rebuild`) and look at the pane there.

### 2026-10-26, CPU machine (kept for the record)

**The user is reworking the site's pages (26/10: "the site is not 100%")**: keep `webapp/README.md`
"Left" as the list; ask before redesigning pages. One launcher now: `webapp/prosumer_site.cmd` (builds
`dist/prosumer/prosumer.exe` the first time and runs it; later runs start it without building; `rebuild` after
changes; `dev` = API --reload with the library from `../src` + Vite on :5173); it replaced
`run.cmd`/`dev.cmd`/`build_exe.cmd`/`run.sh`, one env `webapp/.venv` (`.venv-build` gone). The mkdocs user
guide now builds into `build/docs` (was the confusing top-level `site/`).

Done on 26/10 on the CPU machine: pulled the cloud branch (fast-forward, pushed), library suite 698 passed / 23 skipped,
`webapp/tests` 12 passed (FastAPI etc. added to `~/.venvs/prosumer`); the Windows exe built and checked through
its API: demo with live Open-Meteo, a real Cascavel Fronius 5-min year (read as Fronius Solar.web) with live
ANEEL tariff and bandeira. Then the library fixes the site exposed (README "Left" 3-4): the consumption
outlook's daily range = range of past daily totals (was the sum of hourly extremes), `Report.skipped` (the pages
read it), `app.FOR_PEOPLE` rewords programmer notes on the app's pages, credits' notes translated. Still left: a
browser pass over the pages (after the user's changes).

### 2026-10-23, cloud -> CPU machine (kept for the record)

The cloud's `work-reviewer` pass over `941dae7..f6fc344` (ready with fixes, 1 MAJOR) is fixed in `8676a80`; its
open minors are in `webapp/README.md` "Left" 3.

Done in the cloud on 23/10 (branch `claude/optimistic-lamport-b8s8u1`): the five missing pages, `npm run build`
clean, `webapp/tests/test_api.py` (10 tests, `python -m pytest tests` from `webapp/`), `run.cmd`/`dev.cmd`/
`run.sh`/`requirements.txt`, `server/launch.py` + `prosumer_site.spec` + `build_exe.cmd` (built on Linux: 465 MB,
answers, port fallback), a Playwright check of every page (en/pt, light/dark, 1440 px and a 390 px phone, focus,
table, CSV, cross-filter by day and by month). The user asked mid-way (23/10) for livelier tiles ("3D rounded")
and no overlaps: rounded tiles with layered shadows and a hover lift, KPI cards that tilt toward the pointer,
a pill tab bar; legends one scrolling row clear of the axis names; range whiskers cut at the axis top.
- Library fix found by the site's tests: pandas 3.1 deprecates `dayofweek`/`dayofyear` (12 uses; an error
  under the suite's `filterwarnings`, so CI on the newest pandas would go red): now `day_of_week`/`day_of_year`,
  regression test `tests/test_pandas_compat.py` (a source scan, red before).
- Library issue left open (README "Left" 3): the consumption outlook's daily `low`/`high` is the SUM of the
  hourly 4-week min/max (`outlook._daily`), up to ~13x the day on Dingle H1; a range of daily totals is honest.
- Library change from that review: `Diagnosis.orientation.reliable`, `segments.trend_reported`/`loss_reported`
  (what the notes report, as columns), `analyze(orientation=)`, `app.run` passes a typed roof to the diagnostics.
- In the cloud env (numpy 2.5.4, pandas 3.1.0) `test_benchmark_protocol::test_clear_sky_is_bit_identical` fails
  by 1 ulp on the old code too (environment, not this work): CI on the newest numpy would show it.
- Cloud sandbox note: its proxy drops some TLS connections to Open-Meteo (the library turns it into a message);
  the browser checks used the test suite's fake weather.

### 2026-10-23 morning, CPU machine (kept for the record)

**On "continue": build the site in `webapp/` following `webapp/README.md` "State ... and what is left", steps
1-7 in order** (the five missing pages, `npm run build` and its type errors, `webapp/tests/test_api.py`,
`run.cmd`/`dev.cmd`/`requirements.txt`, the standalone exe, a browser check, the review). What the user
asked on 23/10: the "full v1" of the site, looking like a Power BI report (KPI cards, white tiles on a grey
canvas, page tabs at the bottom, a filter-like Inputs pane, focus mode / show as table / export on each
visual, cross-filter by day) WITH animations, visual objects from open-source tools (no paid service needed:
ECharts, Framer Motion, Leaflet + OpenStreetMap, lucide; the user offered to create an account / API key if
one is ever needed); then the whole site must run from an exe in a standalone folder that carries the
library and every dependency (PyInstaller one-folder; the Windows build and its test happen on the CPU
machine, see README step 5).

- The site lives in `webapp/` of THIS repo (moved on 23/10 from a sibling folder `1Projects/prosumer_site` so
  the cloud can continue; it can become its own private repo later). (The mkdocs build, once the ignored
  top-level `site/`, goes to `build/docs` since 26/10.) Pre-commit runs ruff on `webapp/server/*.py` too (FastAPI's `File()` defaults carry `# noqa: B008`).
- The server is a thin shell over `prosumer.app.run`; nothing of the analysis is re-implemented in the site.
  The page labels the library's codes itself (`web/src/i18n.ts`, `code()`); its notes arrive translated.
- Done on 23/10 besides: pulled the cloud branch (already merged into `main`); suite 694 passed / 23 skipped
  (expected skips), ruff/mypy/`mkdocs build --strict` clean, CI green; `origin` set to the new URL; fix
  `acc0abd` (`app.run` reads a wall-clock file with every hour of the DST changes, with a log note; found on
  the Dingle files; `contracts.DaylightSavingError`). Not done: deleting the merged remote branches
  `claude/cool-pascal-hxh4ol` and `correcoes-v2-gpu` (the auto-mode classifier refused; the user can run
  `git push origin --delete claude/cool-pascal-hxh4ol correcoes-v2-gpu`).
- Library review on 23/10 (quick, by hand): nothing left but the site; open items are optional (speed
  leftovers below) or blocked (outlook trust/skill outside Parana, detailed bills, licence, the teacher's
  written permission).

### 2026-10-21 (kept for the record)

Done on 21/10: **translations EN/PT** (`prosumer.i18n`, ~230 templates; `Report/Outlook/Diagnosis/Bill/
app.Result.to_dict(lang="pt")`, `i18n.message(error, "pt")`; codes, names and licences stay untranslated by
design). pandas 3 turns a text column into its string type and drops the `Note`: tables that carry notes are
built with `i18n.frame`. Also: `app.run` turns failed weather/address/time-zone downloads into messages; fixed
the bare `KeyError` of an unknown Brazilian `connection` (regression tests in `test_app`, `test_economics_brazil`).
The user does not want the project doubled by the translations: keep Portuguese in the catalog only, never
per-language code paths.

Speed (21/10, stopped by the user mid-way, committed after this note): `app.run` on Cascavel's 7 years
~10 s -> ~6 s naive, JSON byte-identical to `24045e5` (checked with a scratch script that runs both trees).
Done: `physics._PoaParts` (fit_orientation computes the plane-independent part once), `diagnostics._roof`
remembered by a fingerprint of its inputs (`_fit_roof` does the work; LRU of 4, lock, returns copies),
`physics.clear_sky_ghi`/`mean_sun` remembered on spans >= 1000 times (`MEMORY` = 6), `_complete_days` without a
lambda per day. Tests of the memories: written in the cloud on 21/10 (below). Second pass in the cloud (21/10,
`library-builder`): `_segment` vectorised (0.5 -> 0.07 s per call) and `clock_offset` centred once (1.2 -> 0.5 s);
`app.run` ~6.0 -> ~4.1 s naive, ~8.3 -> ~6.6 s LightGBM (cloud, 4 CPUs), JSON byte-identical en/pt. Left: reading
the file (~1.5 s cold: dates parsed 4 times; not clearly safe to merge), `_changepoints` runs twice on the same
input, the cold sun inside `clock_offset` (~0.6 s).

**Review of `9119619..24045e5` (work-reviewer, 21/10; verdict: ready with fixes): all 9 findings fixed in the
cloud on 21/10** (branch `claude/cool-pascal-hxh4ol`, `cb3e96c` and the commit after it; each crash fix with
its regression test, checked red on the old code). What changed: `app.run` checks `kind`, `timezone`,
`price.scheme`, ICMS/PIS each in [0, 1) and their sum < 1, `peak_start` (HH:MM, also in
`brazil.branca_blocks`), `gd` (required with PV) with Notes before any download; `read_energy(time_column=)`
not in the file is a message; ANEEL's missing components file is a Note; `analyze` skips the forecast check
(note) when every evaluated test hour is zero (dead inverter); typed-price/typed-rate/"not declared" sources
are Notes; `i18n` renders a `timedelta` as "5 min"/"1 day" (English changed too, was "0 days 00:05:00") and a
monthly `pd.Period` as 2026-02 / 02/2026, joins lists that hold Notes or months; `median_weather` note says
the benchmark's linear model used POA irradiance; `docs/library/app.md` claims corrected; `_ROLE.get`;
`i18n.frame` takes a generator. Left as is: role "weather" also labels measured weather (consistent with the
row name). Tests of the memories written (`test_physics` long-span memory, `test_diagnostics` roof fitted once
across `forecast_ahead` + `diagnose`, a changed value misses, copies, LRU of `ROOF_MEMORY`).
Timings reproduced by the reviewer before the speed commit: 8.0 s naive / 10.5 s default on 60,000 h.

Also done in the cloud on 21/10 (same branch): the example site is a thin shell over `app.run`; `app.run` takes
blank price fields as "not given" and ignores `gd` without PV; CI installs `lightgbm` and runs `-n auto`;
`tests/series.py` (shared helper), `test_economics_app.py` -> `test_economics_pricing.py`; `docs/REPO_MAP.md`
(the map of the repository, with two Mermaid diagrams). Speed of `_segment`/`clock_offset`: given to the
`library-builder` agent. Growatt trust/skill pilot (item 3): blocked here (the full file needs a Kaggle login).

Review of `24045e5..HEAD` (work-reviewer, 21/10): **ready with fixes, nothing MAJOR**; speed commits checked
byte-identical (en/pt) on 7 years with steps, vectorised `_segment` = old loop on 3000 cases, the 9 earlier
findings fixed with red-before tests, REPO_MAP names verified, full suite 691 passed. Its findings 1-8 fixed the
same day (example bill message and % tax messages, ported peak-hour and GD II tests to `test_app`, `mean_sun`
cache index, quiet bootstrap NaN, CI paths for `examples/` and `docs/library/`, app.md timing, REPO_MAP import
notes). Left: nit 9 (example shows ANEEL codes, "Price: flat"); a nearly dead test period (one non-zero hour)
still scores meaningless numbers without a note (a threshold would be a constant chosen on nothing).

The user's decision (21/10), done: the branch `claude/cool-pascal-hxh4ol` was reviewed, fixed and merged into
`main` (fast-forward, `9be5078`).

### The list of 2026-10-19 (item 2 done on 21/10)

Done on 19/10 (all pushed): review fixes F2/F4/F8/F9 and `analyze(bias_days=, calibration_days=)` (`3898067`);
`app.run` runs LightGBM in the forecast check by default (`models`: lightgbm/naive/all), `Result.charts`
(daily history, test hours = `Report.hourly`, clear-day performance), fix of the past folds of `analyze`
(`7895d7f`). Licence: decided to stay PRIVATE for now (all rights reserved; site installs from the private
repo); recommended path when publishing is in the author's private notes only: AGPL-3.0 + dual licensing,
product layer closed, exception for `embedded` output; check the employer's ownership (Lei 9.609 art. 4), university
IP rules, patents, AI-written code first.

The user asked to do groups 1 and 2 of "is the library done" (library first, then the site):
1. **Review** `9119619..7895d7f` with the `work-reviewer` (no agents were allowed on 19/10).
2. **Translations EN/PT (decided: both, switchable)**: ~90 notes (`analysis` 27, `outlook` 15, `brazil` 13,
   `diagnostics` 9, `economics.core` 7, `quality` 5, readers), the app's log/errors/`pending`. Design chosen
   but not started: `Note(str)` subclass whose text is English (nothing breaks) carrying `key` + params; one
   catalog key -> (en, pt); PT numbers with a decimal comma; nested Notes for fragments; `Result.to_dict(lang=)`
   translates; a test that the app's JSON in pt has no untranslated note on the tested paths.
3. **Group 2 without the roof pilots** (the user said skip them for now): the outlook's trust/skill outside
   Parana could be checked on the Growatt India file (2026-03..09, overlaps the Open-Meteo previous-runs
   archive; a light pilot, gate first); bills (GD I 21%, branca with PV) need real detailed bills: blocked.
4. **Speed**: `app.run` on 7 years of hourly PV ~9 s naive / ~12 s LightGBM; the roof is fitted TWICE (outlook
   and diagnose, ~2 s each; `physics.solar_position` recomputed per grid point): fit once / cache the sun.
5. **Tests (asked 19/10)**: 30 files in `tests/` (one per module, flat, no conftest; helpers `aneel_fake.py`,
   `wasm_c.py`, `fixtures/`), 683 pass (21/10) in ~110 s with `-n 6` (12 logical CPUs; `-n 8` is slower,
   `--dist worksteal` no gain: keep `-n 6`). ~480 s of test time: `test_diagnostics` 113 s, `test_analysis` 68,
   `test_forecast_parity` 63 (two benchmark combinations by default, one 45 s), `test_outlook` 50,
   `test_benchmark_protocol` 45. Redundancy found: `examples/site_local/app.py` re-implements `prosumer.app`
   (own `_pricing`, `_peak_hours`, the 7 steps) and `test_example_site.py` re-tests it: make the example a thin
   shell over `app.run` (or retire it when the TS site exists); `_series` helper copied in 6 test files;
   `test_economics_app.py` tests `analyze(economics=)`, not the app (misnamed). CI installs only `dev,plots`
   (no LightGBM: its tests and the app's default path skip there) and runs pytest serially: add `lightgbm`
   and `-n auto`.
6. PVDAQ + measured-roof pilots (gates `7bee35e`, `0b985d2`): only with memory to spare and the user's OK.
7. Then the TypeScript site: STARTED 23/10 in `webapp/` (React + Vite + TS + Tailwind, FastAPI serving the
   build, `run.cmd`, like `1Projects/Keyword_map`); see "Where to continue" and `webapp/README.md`.
