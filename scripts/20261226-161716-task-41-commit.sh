#!/usr/bin/env bash
# task-41-commit.sh — commita src/components/CardPersonagem.tsx
set -euo pipefail

echo "==> task-41-commit: CardPersonagem (Vocação + Inventário)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/components/CardPersonagem.tsx"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi
git commit -m "feat(ui): task-41 — CardPersonagem com modal de Vocação e Inventário de Armas"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"