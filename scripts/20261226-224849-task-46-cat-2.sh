#!/usr/bin/env bash
# task-46-cat2.sh — seed + regras de shikigami (só o necessário)
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

echo "===== shikigamis-seed.json ====="
cat "$RAIZ/data/decks/shikigamis-seed.json"
echo ""

echo "===== rules-global 165-200 (Mestre de Shikigami) ====="
sed -n '165,200p' "$RAIZ/data/config/rules-global.json"

echo "===== rules-global 240-300 (shikigamis) ====="
sed -n '240,300p' "$RAIZ/data/config/rules-global.json"

echo "OK"