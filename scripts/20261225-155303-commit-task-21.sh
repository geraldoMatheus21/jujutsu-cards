#!/usr/bin/env bash
# task-21-commit.sh — commita docs/tasks.md
set -euo pipefail

echo "==> task-21-commit: docs/tasks.md"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="docs/tasks.md"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "docs: task-21 — catálogo de tasks (executadas + sugestões)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"