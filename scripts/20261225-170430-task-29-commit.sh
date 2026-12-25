#!/usr/bin/env bash
# task-29-commit.sh — commita data/config/rules-global.json
set -euo pipefail

echo "==> task-29-commit: rules-global.json (+4 artes marciais x 4 técnicas)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/config/rules-global.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(rules): task-29 — 4 artes marciais x 4 técnicas (16 técnicas com custo EA, modificadores, alcance e efeito adicional)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"