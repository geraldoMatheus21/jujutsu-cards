#!/usr/bin/env bash
# task-7-commit.sh — commita data/decks/morte-do-feto-seed.json
set -euo pipefail

echo "==> task-7-commit: manifesto morte-do-feto-seed"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/decks/morte-do-feto-seed.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "seed(jujutsu-cards): task-7 — manifesto do deck morte-do-feto-seed"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"