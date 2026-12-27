#!/usr/bin/env bash
# t01-cat.sh — revisão T01: App→Arena (props, hooks, re-renders)
# Só leitura. Não escreve, não commita.
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> T01-cat: App.tsx + ArenaCombateTatico.tsx"

echo ""
echo "===== 1) Tamanhos ====="
for f in src/App.tsx src/components/ArenaCombateTatico.tsx; do
  if [ -f "$RAIZ/$f" ]; then
    echo "$f: $(wc -l < "$RAIZ/$f") linhas, $(wc -c < "$RAIZ/$f") bytes"
  else
    echo "$f: (não existe)"
  fi
done

echo ""
echo "===== 2) App.tsx: JSX de <ArenaCombateTatico ...> ====="
if [ -f "$RAIZ/src/App.tsx" ]; then
  awk '
    /<ArenaCombateTatico/ { found=1 }
    found { printf "%d: %s\n", NR, $0 }
    found && /\/>/ { found=0 }
  ' "$RAIZ/src/App.tsx" || echo "(não achei <ArenaCombateTatico)"
else
  echo "(src/App.tsx não existe)"
fi

echo ""
echo "===== 3) App.tsx: hooks (useState/useMemo/useCallback/useEffect/useRef) ====="
if [ -f "$RAIZ/src/App.tsx" ]; then
  grep -nE '\buse(State|Memo|Callback|Effect|Ref)\b' "$RAIZ/src/App.tsx" || echo "(nada)"
fi

echo ""
echo "===== 4) App.tsx: chamadas a inicializarPartida ====="
if [ -f "$RAIZ/src/App.tsx" ]; then
  grep -n 'inicializarPartida' "$RAIZ/src/App.tsx" || echo "(não achei)"
fi

echo ""
echo "===== 5) ArenaCombateTatico.tsx: interface + assinatura ====="
if [ -f "$RAIZ/src/components/ArenaCombateTatico.tsx" ]; then
  grep -nE 'export interface|export function|ArenaCombateTaticoProps' "$RAIZ/src/components/ArenaCombateTatico.tsx" || echo "(nada)"
fi

echo ""
echo "===== 6) ArenaCombateTatico.tsx: hooks ====="
if [ -f "$RAIZ/src/components/ArenaCombateTatico.tsx" ]; then
  grep -nE '\buse(State|Memo|Callback|Effect|Ref)\b' "$RAIZ/src/components/ArenaCombateTatico.tsx" || echo "(nada)"
fi

echo ""
echo "===== 7) ArenaCombateTatico.tsx: uso de deps.* ====="
if [ -f "$RAIZ/src/components/ArenaCombateTatico.tsx" ]; then
  grep -n 'deps\.' "$RAIZ/src/components/ArenaCombateTatico.tsx" || echo "(nada)"
fi

echo ""
echo "OK"