#!/usr/bin/env bash
# task-18-commit.sh — commita src/engine/deck.ts
set -euo pipefail

echo "==> task-18-commit: engine/deck.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/deck.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-18 — deck de cartas + distribuição por turno (3 golpes + 1 outro)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"