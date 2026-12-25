#!/usr/bin/env bash
# task-8-commit.sh — commita src/engine/mitigacao.ts
set -euo pipefail

echo "==> task-8-commit: engine/mitigacao.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/mitigacao.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-8 — motor de mitigação de dano (fórmula LoL + switch EA + bloqueio + escudo)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"