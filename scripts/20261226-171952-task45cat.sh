#!/usr/bin/env bash
# task-45-cat.sh — imprime src/engine/acao.ts pra inspeção
set -euo pipefail

echo "==> task-45-cat: src/engine/acao.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/acao.ts"

[ -f "$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

echo "TAMANHO: $(wc -c < "$FILE") bytes, $(wc -l < "$FILE") linhas"
echo "===== INICIO acao.ts ====="
cat "$FILE"
echo ""
echo "===== FIM acao.ts ====="
echo "OK: cat concluído"