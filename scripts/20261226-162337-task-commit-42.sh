#!/usr/bin/env bash
# task-42-commit.sh — commita src/engine/tests/partida.test.ts
set -euo pipefail

echo "==> task-42-commit: engine/tests/partida.test.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/tests/partida.test.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi
git commit -m "test(engine): task-42 — integração de partida completa (Nobara vs Megumi, Yuji vs Nanami, Torcer, congelamento pós-vitória)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"