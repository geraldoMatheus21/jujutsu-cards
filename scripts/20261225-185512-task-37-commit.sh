#!/usr/bin/env bash
# task-37-commit.sh — commita src/data/loader.ts
set -euo pipefail

echo "==> task-37-commit: data/loader.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/data/loader.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(data): task-37 — loader estático tipado (rules-global, seed, shikigamis, 5 fichas) + validação lazy com cache"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"