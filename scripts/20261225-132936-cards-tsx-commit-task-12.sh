#!/usr/bin/env bash
# task-12-commit.sh — commita src/components/CardPersonagem.tsx
set -euo pipefail

echo "==> task-12-commit: components/CardPersonagem.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/components/CardPersonagem.tsx"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(ui): task-12 — CardPersonagem (Página 1: 2 colunas, foguinho, barreira, skills)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"