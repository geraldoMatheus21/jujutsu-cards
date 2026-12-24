#!/usr/bin/env bash
# task-3-commit.sh — commita data/characters/02-megumi-fushiguro-morte-feto.json
set -euo pipefail

echo "==> task-3-commit: ficha 02 (Megumi Fushiguro)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/02-megumi-fushiguro-morte-feto.json"

[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-3 — ficha 02 Megumi Fushiguro"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"