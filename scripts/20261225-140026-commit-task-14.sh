#!/usr/bin/env bash
# task-14-commit.sh — commita data/config/rules-global.json
set -euo pipefail

echo "==> task-14-commit: rules-global.json (+ cursed tools + rarity + knife)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/config/rules-global.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(rules): task-14 — ferramentas amaldiçoadas (EA sempre ativa) + raridade + item faca-amaldicoada (raridade 2)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"