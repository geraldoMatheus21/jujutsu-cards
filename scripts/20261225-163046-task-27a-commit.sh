#!/usr/bin/env bash
# task-27a-commit.sh — commita data/config/rules-global.json
set -euo pipefail

echo "==> task-27a-commit: rules-global.json (faca: flat + mult)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/config/rules-global.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(rules): task-27a — faca-amaldicoada ganha dano_ea_flat (plano) + dano_ea_mult (percentual)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"