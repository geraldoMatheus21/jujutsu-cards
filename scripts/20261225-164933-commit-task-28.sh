#!/usr/bin/env bash
# task-28-commit.sh — commita src/engine/tests/motor.test.ts
set -euo pipefail

echo "==> task-28-commit: engine/tests/motor.test.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/tests/motor.test.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "test(engine): task-28 — suíte de testes unitários dos 7 módulos (mitigacao, switchEa, torcer, prego, deck, pacto, barreira)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"