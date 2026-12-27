#!/usr/bin/env bash
# task-46-cat.sh — imprime shikigamis-seed.json + tipos relevantes
set -euo pipefail

echo "==> task-46-cat: seed de shikigamis + estado atual"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

SEED="$RAIZ/data/decks/shikigamis-seed.json"
if [ -f "$SEED" ]; then
  echo "===== data/decks/shikigamis-seed.json ====="
  cat "$SEED"
  echo ""
else
  echo "AVISO: $SEED não existe"
fi

echo "===== grep shikigami em src/ ====="
grep -rni 'shikigami' "$RAIZ/src/" 2>/dev/null | head -80 || echo "(nada em src/)"

echo "===== grep Mestre de Shikigami em data/ ====="
grep -rni 'mestre.*shikigami\|shikigami' "$RAIZ/data/" 2>/dev/null | head -40 || echo "(nada em data/)"

echo "OK: cat concluído"