#!/usr/bin/env bash
# task-45-cat2.sh — imprime cabeçalho, helpers e onde alcance é usado em acao.ts
set -euo pipefail

echo "==> task-45-cat2: topo + helpers de src/engine/acao.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/acao.ts"

[ -f "$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

echo "TOTAL: $(wc -l < "$FILE") linhas"

echo ""
echo "===== 1) PRIMEIRAS 80 LINHAS (imports + tipos) ====="
sed -n '1,80p' "$FILE"

echo ""
echo "===== 2) ASSINATURAS DOS HELPERS acao* ====="
grep -nE '^(function|const) acao[A-Za-z0-9_]*' "$FILE" || true

echo ""
echo "===== 3) OCORRENCIAS DE 'alcance' ====="
grep -n 'alcance' "$FILE" || true

echo ""
echo "===== 4) OCORRENCIAS DE 'range' ====="
grep -n 'range' "$FILE" || true

echo ""
echo "===== 5) OCORRENCIAS DE 'distancia' ====="
grep -n 'distancia' "$FILE" || true

echo ""
echo "===== 6) TIPO PartidaEstado (grep no repo) ====="
grep -rn 'PartidaEstado' "$RAIZ/src/types/" 2>/dev/null || echo "(não achei em src/types/)"

echo ""
echo "OK: cat2 concluído"