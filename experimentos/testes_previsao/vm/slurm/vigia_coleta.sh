#!/bin/bash
# Vigia da coleta diaria (coleta_ensembles.sbatch), rodado pelo cron do usuario a cada hora.
# Por que: a corrente vive de UM job pendente no Slurm. Em 04/12/2026 01:12 UTC o admin reconfigurou e reiniciou o
# slurmctld, a fila pendente sumiu (job 1147) e a coleta parou sem log nenhum. Se nao houver job coleta_ens
# (pendente OU rodando), este vigia submete um agora: ele coleta hoje se o arquivo do dia faltar (idempotente) e
# re-agenda amanha 02:30 UTC. Barato: um squeue por hora.
# Instalar:  (crontab -l 2>/dev/null; echo "15 * * * * $HOME/Projeto_IA/prosumer/experimentos/testes_previsao/vm/slurm/vigia_coleta.sh") | crontab -
# Parar tudo: remover a linha do crontab (crontab -e) E scancel -n coleta_ens.
set -u
REPO=${REPO:-$HOME/Projeto_IA/prosumer}
BASE=${BASE:-$HOME/Projeto_IA}
export PATH=/usr/bin:/bin:$PATH
fila=$(squeue -h -u "$USER" -n coleta_ens -t PENDING,RUNNING,CONFIGURING 2>&1) || exit 0   # slurmctld fora: tenta na proxima hora
[ -n "$fila" ] && exit 0
id=$(sbatch --parsable --output="$BASE/logs/coleta_ens-%j.out" --export=ALL,REPO="$REPO",BASE="$BASE" \
  "$REPO/experimentos/testes_previsao/vm/slurm/coleta_ensembles.sbatch") || exit 0
echo "$(date -u '+%Y-%m-%d %H:%M') UTC vigia_coleta: corrente coleta_ens sumiu da fila, resubmetida (job $id)" >> "$BASE/STATUS.md"
