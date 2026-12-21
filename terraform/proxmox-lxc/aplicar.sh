#!/usr/bin/env bash
# aplicar.sh [terraform|tofu] [plan|apply|destroy] — roda o ciclo com a ferramenta escolhida.
# Lê os segredos do .env (TF_VAR_*), nunca de argumento de linha de comando.
set -euo pipefail
cd "$(dirname "$0")"

FERRAMENTA=${1:-tofu}
ACAO=${2:-plan}
command -v "$FERRAMENTA" >/dev/null || { echo "ERRO: $FERRAMENTA não instalado" >&2; exit 1; }
[ -f .env ] || { echo "ERRO: crie o .env a partir do .env.example" >&2; exit 1; }
set -a; . ./.env; set +a

"$FERRAMENTA" init -input=false
"$FERRAMENTA" fmt -check
"$FERRAMENTA" validate
case "$ACAO" in
  plan)    "$FERRAMENTA" plan ;;
  apply)   "$FERRAMENTA" apply ;;      # pede confirmação de propósito (sem -auto-approve)
  destroy) "$FERRAMENTA" destroy ;;
  *) echo "ação inválida: $ACAO (plan|apply|destroy)" >&2; exit 1 ;;
esac
