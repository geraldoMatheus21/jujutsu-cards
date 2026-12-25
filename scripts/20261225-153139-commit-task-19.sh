#!/usr/bin/env bash
# task-19-commit.sh — commita src/engine/pactoVinculativo.ts
set -euo pipefail

echo "==> task-19-commit: engine/pactoVinculativo.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/pactoVinculativo.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-19 — pacto vinculativo (elegibilidade por categoria Pacto, uso único, flags, buffs)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"