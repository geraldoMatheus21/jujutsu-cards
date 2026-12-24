#!/usr/bin/env bash
# task-5-commit.sh — commita data/characters/04-kento-nanami-morte-feto.json
set -euo pipefail

echo "==> task-5-commit: ficha 04 (Kento Nanami)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/04-kento-nanami-morte-feto.json"

[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-5 — ficha 04 Kento Nanami"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"