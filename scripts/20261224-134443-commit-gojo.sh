#!/usr/bin/env bash
# task-6-commit.sh — commita data/characters/05-satoru-gojo-primeira-temporada.json
set -euo pipefail

echo "==> task-6-commit: ficha 05 (Satoru Gojo)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/05-satoru-gojo-primeira-temporada.json"

[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-6 — ficha 05 Satoru Gojo"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"