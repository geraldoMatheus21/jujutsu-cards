#!/usr/bin/env bash
# task-17-commit.sh — commita as 5 fichas (+nivel_luta +pacto)
set -euo pipefail

echo "==> task-17-commit: 5 fichas (+nivel_luta +pacto)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

FILES=(
  "data/characters/01-yuji-itadori-morte-feto.json"
  "data/characters/02-megumi-fushiguro-morte-feto.json"
  "data/characters/03-nobara-kugisaki-morte-feto.json"
  "data/characters/04-kento-nanami-morte-feto.json"
  "data/characters/05-satoru-gojo-primeira-temporada.json"
)

for f in "${FILES[@]}"; do
  [ -f "$RAIZ/$f" ] || { echo "ERRO: $f não existe em $RAIZ" >&2; exit 1; }
done

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

git add "${FILES[@]}"
if git diff --cached --quiet; then echo "SKIP: nada pra commitar (já em dia)"; exit 0; fi
git commit -m "chore(seed): task-17 — +12_nivel_luta +flags pacto_vinculativo nas 5 fichas"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"