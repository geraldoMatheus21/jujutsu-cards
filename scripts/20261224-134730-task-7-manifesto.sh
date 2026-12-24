#!/usr/bin/env bash
# task-7-write.sh — gera data/decks/morte-do-feto-seed.json a partir das 5 fichas
set -euo pipefail

echo "==> task-7-write: manifesto do deck morte-do-feto-seed"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
CHAR_DIR="$RAIZ/data/characters"
FILE="$RAIZ/data/decks/morte-do-feto-seed.json"

CHAR_FILES=(
  "01-yuji-itadori-morte-feto.json"
  "02-megumi-fushiguro-morte-feto.json"
  "03-nobara-kugisaki-morte-feto.json"
  "04-kento-nanami-morte-feto.json"
  "05-satoru-gojo-primeira-temporada.json"
)

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

entries=()
for fn in "${CHAR_FILES[@]}"; do
  f="$CHAR_DIR/$fn"
  [ -f "$f" ] || { echo "ERRO: ficha ausente: $f (rode task-2..6 antes)" >&2; exit 1; }
  id="$(sed -n 's/.*"id": *"\([^"]*\)".*/\1/p' "$f" | head -n1)"
  nome="$(sed -n 's/.*"name": *"\([^"]*\)".*/\1/p' "$f" | head -n1)"
  [ -n "$id" ] || { echo "ERRO: 'id' não encontrado em $fn" >&2; exit 1; }
  [ -n "$nome" ] || { echo "ERRO: 'name' não encontrado em $fn" >&2; exit 1; }
  entries+=("    { \"id\": \"$id\", \"name\": \"$nome\", \"file\": \"data/characters/$fn\" }")
done

{
  echo '{'
  echo '  "deck": "morte-do-feto-seed",'
  echo '  "nome": "Morte do Feto — Seed",'
  echo '  "versao": "1.0.0",'
  echo '  "arc": "A Morte do Feto Amaldiçoado",'
  echo '  "rules_ref": "data/config/rules-global.json",'
  echo '  "characters": ['
  last=$(( ${#entries[@]} - 1 ))
  for i in "${!entries[@]}"; do
    if [ "$i" -lt "$last" ]; then
      echo "${entries[$i]},"
    else
      echo "${entries[$i]}"
    fi
  done
  echo '  ]'
  echo '}'
} > "$TMP"

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then
    echo "SKIP: $FILE já está idêntico"
    exit 0
  fi
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  echo "--- diff (atual < > novo) ---" >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"