#!/usr/bin/env bash
# task-34-commit.sh — commita src/engine/turno.ts
set -euo pipefail

echo "==> task-34-commit: engine/turno.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/turno.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-34 — máquina de fases do turno (inicio/compra/acao/resolucao/fim + avancarFase + avancarAteAcao)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"