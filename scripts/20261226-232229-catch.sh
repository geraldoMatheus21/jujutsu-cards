#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/scripts/20261226-230700-fila-1.sh"

if [ ! -f "$FILE" ]; then
  echo "ERRO: $FILE não existe" >&2
  exit 1
fi

echo "===== file ====="
file "$FILE"

echo ""
echo "===== primeiras 5 linhas (cat -A) ====="
head -5 "$FILE" | cat -A

echo ""
echo "===== contagem de CR ====="
CR_COUNT=$(tr -cd '\r' < "$FILE" | wc -c | tr -d ' ')
LF_COUNT=$(tr -cd '\n' < "$FILE" | wc -c | tr -d ' ')
echo "CR=$CR_COUNT  LF=$LF_COUNT"

if [ "$CR_COUNT" -gt 0 ]; then
  echo "VEREDITO: arquivo tem CR — CRLF confirmado (fix deve ser no parser)"
else
  echo "VEREDITO: sem CR — não é CRLF, investigar outro caminho"
fi