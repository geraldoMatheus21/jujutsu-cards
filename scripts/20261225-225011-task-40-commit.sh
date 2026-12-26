#!/usr/bin/env bash
# task-40-commit.sh — commita src/components/ArenaCombate.tsx
set -euo pipefail

echo "==> task-40-commit: components/ArenaCombate.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/components/ArenaCombate.tsx"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(ui): task-40 — ArenaCombate (2 painéis, barra de ações, log com auto-scroll, pré-batalha com CardPersonagem)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"