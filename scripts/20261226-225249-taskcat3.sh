#!/usr/bin/env bash
# task-46-cat3.sh — só o seed e a vocação Mestre de Shikigami
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== A) shikigamis-seed.json ==="
cat "$RAIZ/data/decks/shikigamis-seed.json"

echo ""
echo "=== B) rules-global 170-200 ==="
sed -n '170,200p' "$RAIZ/data/config/rules-global.json"

echo "OK"