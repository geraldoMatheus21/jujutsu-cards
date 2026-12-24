#!/usr/bin/env bash
# task-4-diagnose.sh — estado do Nobara vs git (não modifica nada)
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/03-nobara-kugisaki-morte-feto.json"

echo "RAIZ=$RAIZ"
echo "FILE=$FILE"
echo "---"

if [ -f "$RAIZ/$FILE" ]; then
  echo "arquivo: EXISTE ($(wc -c < "$RAIZ/$FILE") bytes)"
else
  echo "arquivo: NÃO EXISTE"
fi

cd "$RAIZ"
if git ls-files --error-unmatch "$FILE" >/dev/null 2>&1; then
  echo "no HEAD (tracked): SIM"
else
  echo "no HEAD (tracked): NÃO"
fi

echo "---"
echo "git status --short -- '$FILE':"
git status --short -- "$FILE" || true

echo "---"
echo "git log --oneline -3:"
git log --oneline -3 || true