#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

echo "===== 1) data/ com reacao ====="
grep -rn 'reacao' "$RAIZ/data/" 2>/dev/null | head -60 || echo "(nada)"

echo ""
echo "===== 2) tipos de gatilho ====="
grep -rn 'ao_receber\|ao_sofrer\|ao_quebrar' "$RAIZ/data/" 2>/dev/null | head -60 || echo "(nada)"

echo ""
echo "===== 3) arquivos que citam reacao em src/ ====="
grep -rn 'reacao' "$RAIZ/src/" 2>/dev/null | head -40 || echo "(nada)"

echo ""
echo "===== 4) acao.ts: assinatura do resolvedor + como chama helpers ====="
grep -nE '^(export )?function |resolverAcao' "$RAIZ/src/engine/acao.ts" | head -30

echo ""
echo "===== 5) prego.ts: EstadoAlvo ====="
if [ -f "$RAIZ/src/engine/prego.ts" ]; then
  grep -nE 'interface EstadoAlvo|export.*EstadoAlvo' -A 8 "$RAIZ/src/engine/prego.ts" | head -20
else
  echo "(prego.ts não existe)"
fi

echo ""
echo "OK"