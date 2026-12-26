#!/usr/bin/env bash
# task-38-commit.sh — commita src/App.tsx
set -euo pipefail

echo "==> task-38-commit: App.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/App.tsx"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(ui): task-38 — shell da app com 3 abas (Ficha & Card / Tabela & Probabilidade / Arena placeholder) + tema dark"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"