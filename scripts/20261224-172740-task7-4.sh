#!/usr/bin/env bash
# task-7-write.sh — cria data/decks/morte-do-feto-seed.json
set -euo pipefail

echo "==> task-7-write: manifesto morte-do-feto-seed"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

mkdir -p "$RAIZ/data/decks"

cat > "$RAIZ/data/decks/morte-do-feto-seed.json" <<'EOF'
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

echo "OK: manifesto escrito"