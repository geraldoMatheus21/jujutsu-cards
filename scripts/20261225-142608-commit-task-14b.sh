#!/usr/bin/env bash
# task-14b-commit.sh — commita data/config/rules-global.json
set -euo pipefail

echo "==> task-14b-commit: rules-global.json (7 tiers + 3 graus novos)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/config/rules-global.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(rules): task-14b — 7 tiers de raridade ↔ 7 graus; +4º Grau, +Semi-1º Grau, +Especial Calamidade"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"