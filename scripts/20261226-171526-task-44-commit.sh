#!/usr/bin/env bash
# task-44-commit.sh — commita src/engine/posicionamento.ts
set -euo pipefail

echo "==> task-44-commit: engine/posicionamento.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/posicionamento.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi
git commit -m "feat(engine): task-44 — posicionamento em grid linear (alcance em casas, deslocamento, empurrar/puxar)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"