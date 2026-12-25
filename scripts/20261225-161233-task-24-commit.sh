#!/usr/bin/env bash
# task-24-commit.sh — commita data/config/rules-global.json
set -euo pipefail

echo "==> task-24-commit: rules-global.json (+buff pact constants +nivel_luta_curva)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/config/rules-global.json"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(rules): task-24 — externaliza buffs do pacto + nivel_luta_curva desacoplada do switch_ea_mult"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"