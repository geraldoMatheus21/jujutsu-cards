#!/usr/bin/env bash
# task-27b-commit.sh — commita src/engine/torcer.ts
set -euo pipefail

echo "==> task-27b-commit: engine/torcer.ts (+sem_cura guard +sangramento_ativo)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="src/engine/torcer.ts"
[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "$FILE"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "feat(engine): task-27b — guarda sem_cura (bloqueia cura convencional) + sangramento_ativo + via de cura (reversão bypassa)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"