#!/usr/bin/env bash
# task-20-commit.sh — commita src/engine/barreiraEncomendada.ts
set -euo pipefail

echo "==> task-20-commit: engine/barreiraEncomendada.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/barreiraEncomendada.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-20 — barreira encomendada (HP escalado por nivel_luta + resistência EA+nível + dano LoL)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"