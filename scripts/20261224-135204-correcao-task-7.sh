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

# --- extrai id e name das 5 fichas ---
entries=()
for fn in "${CHAR_FILES[@]}"; do
  f="$CHAR_DIR/$fn"
  [ -f "$f" ] || { echo "ERRO: ficha ausente: $f" >&2; exit 1; }
  id="$(grep -m1 '"id":' "$f" | cut -d'"' -f4)"
  nome="$(grep -m1 '"name":' "$f" | cut -d'"' -f4)"
  [ -n "$id" ] || { echo "ERRO: 'id' não extraído de $fn" >&2; exit 1; }
  [ -n "$nome" ] || { echo "ERRO: 'name' não extraído de $fn" >&2; exit 1; }
  entries+=("    { \"id\": \"$id\", \"name\": \"$nome\", \"file\": \"data/characters/$fn\" }")
done

# --- monta o manifesto ---
cat > "$TMP" <<'EOF'
{
  "deck": "morte-do-feto-seed",
  "nome": "Morte do Feto — Seed",
  "versao": "1.0.0",
  "arc": "A Morte do Feto Amaldiçoado",
  "rules_ref": "data/config/rules-global.json",
  "characters": [
EOF

last=$(( ${#entries[@]} - 1 ))
for i in "${!entries[@]}"; do
  if [ "$i" -lt "$last" ]; then
    echo "${entries[$i]}," >> "$TMP"
  else
    echo "${entries[$i]}" >> "$TMP"
  fi
done

cat >> "$TMP" <<'EOF'
  ]
}
EOF

# --- safe overwrite ---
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