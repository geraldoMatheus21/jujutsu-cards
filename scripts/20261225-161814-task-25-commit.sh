#!/usr/bin/env bash
# task-25-commit.sh — commita src/engine/pactoVinculativo.ts
set -euo pipefail

echo "==> task-25-commit: engine/pactoVinculativo.ts (buffs externos + desativar)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/pactoVinculativo.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-25 — pacto vinculativo lê buffs do rules-global + desativar() com guard de permanência"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"