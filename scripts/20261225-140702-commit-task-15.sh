#!/usr/bin/env bash
# task-15-commit.sh — commita data/characters/01-yuji-itadori-morte-feto.json
set -euo pipefail

echo "==> task-15-commit: ficha 01 (Yuji) — resolve pendência da faca"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/01-yuji-itadori-morte-feto.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "chore(seed): task-15 — resolve pending_tasks do Yuji (faca-amaldicoada catalogada na task 14)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"