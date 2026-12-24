#!/usr/bin/env bash
# task-4-commit.sh — commita data/characters/03-nobara-kugisaki-morte-feto.json
set -euo pipefail

echo "==> task-4-commit: ficha 03 (Nobara Kugisaki)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="data/characters/03-nobara-kugisaki-morte-feto.json"

[ -f "$RAIZ/$FILE" ] || { echo "ERRO: $FILE não existe em $RAIZ" >&2; exit 1; }

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

# Já commitado? (mostra o último commit que tocou o arquivo, se houver)
LAST="$(git log -1 --pretty='%h %s' -- "$FILE" 2>/dev/null || true)"
[ -n "$LAST" ] && echo "último commit nesse arquivo: $LAST"

git add "$FILE"
if git diff --cached --quiet; then
  echo "SKIP: nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-4 — ficha 03 Nobara Kugisaki"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"