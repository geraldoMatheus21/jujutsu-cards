#!/usr/bin/env bash
set -euo pipefail

echo "==> fix-commit-queue-test"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH'" >&2

for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19; do
  F="docs/queue-test/task-$n.txt"
  [ -f "$F" ] || { echo "ERRO: falta $F" >&2; exit 1; }
  git add "$F"
done

if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar"
  exit 0
fi

git -c user.name="maquinario" -c user.email="maquinario@local" \
  commit -m "chore(test): queue-batch — 19 arquivos de teste"

echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"