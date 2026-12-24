#!/usr/bin/env bash
# task-7-write.sh — gera data/decks/morte-do-feto-seed.json (manifesto)
set -euo pipefail

echo "==> task-7-write: manifesto morte-do-feto-seed"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/decks/morte-do-feto-seed.json"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

# Sanidade: as 5 fichas existem?
for f in \
  "01-yuji-itadori-morte-feto.json" \
  "02-megumi-fushiguro-morte-feto.json" \
  "03-nobara-kugisaki-morte-feto.json" \
  "04-kento-nanami-morte-feto.json" \
  "05-satoru-gojo-primeira-temporada.json"; do
  [ -f "$RAIZ/data/characters/$f" ] || { echo "ERRO: ficha ausente: $f" >&2; exit 1; }
done

cat > "$TMP" <<'EOF'
{
  "deck": "morte-do-feto-seed",
  "nome": "Morte do Feto — Seed",
  "versao": "1.0.0",
  "arc": "A Morte do Feto Amaldiçoado",
  "rules_ref": "data/config/rules-global.json",
  "characters": [
    { "id": "yuji-itadori-morte-feto", "name": "Yuji Itadori", "file": "data/characters/01-yuji-itadori-morte-feto.json" },
    { "id": "megumi-fushiguro-morte-feto", "name": "Megumi Fushiguro", "file": "data/characters/02-megumi-fushiguro-morte-feto.json" },
    { "id": "nobara-kugisaki-morte-feto", "name": "Nobara Kugisaki", "file": "data/characters/03-nobara-kugisaki-morte-feto.json" },
    { "id": "kento-nanami-morte-feto", "name": "Kento Nanami", "file": "data/characters/04-kento-nanami-morte-feto.json" },
    { "id": "satoru-gojo-primeira-temporada", "name": "Satoru Gojo", "file": "data/characters/05-satoru-gojo-primeira-temporada.json" }
  ]
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then
    echo "SKIP: $FILE já está idêntico"
    exit 0
  fi
  echo "AVISO: $FILE existe e difere — sobrescrevendo (arquivo gerado)." >&2
  diff -u "$FILE" "$TMP" >&2 || true
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE"