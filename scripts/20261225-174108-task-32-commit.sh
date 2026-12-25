#!/usr/bin/env bash
# task-32-commit.sh — commita data/decks/shikigamis-seed.json
set -euo pipefail

echo "==> task-32-commit: decks/shikigamis-seed.json"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/decks/shikigamis-seed.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(seed): task-32 — shikigamis-seed (4 tokens Dez Sombras: Cão Divino, Nue, Sapo, Orochi)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"