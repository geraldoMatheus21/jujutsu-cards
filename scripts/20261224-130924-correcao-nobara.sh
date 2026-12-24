#!/usr/bin/env bash
# task-4-write.sh — cria data/characters/03-nobara-kugisaki-morte-feto.json
set -euo pipefail

echo "==> task-4-write: ficha 03 (Nobara Kugisaki)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/characters/03-nobara-kugisaki-morte-feto.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "id": "nobara-kugisaki-morte-feto",
  "name": "Nobara Kugisaki",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "2º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 28,
    "4_ea_base": 55,
    "5_def_base": 4,
    "6_atk_base": 6,
    "7_manipulacao_ea": "2º Grau",
    "8_vocacao": ["Feitiço"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": "martelo",
      "deck_capacity": "pregos-e-boneco",
      "pending_tasks": []
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    }
  },
  "nivel_barreira": 0,
  "skills": [
    {
      "id": "atirar-prego",
      "nome": "Atirar Prego",
      "descricao": "Disparo com ou sem EA; pregos sem EA não podem ativar o Grampo.",
      "efeito": { "marca_prego": true, "permite_ea": true, "com_ea_hab_grampo": true }
    },
    {
      "id": "grampo",
      "nome": "Grampo (Hairpin)",
      "descricao": "Detona os pregos marcados com EA cravados no alvo. Bloqueado se o prego não tem EA.",
      "efeito": { "requer_prego_com_ea": true, "detona_marcas": true }
    },
    {
      "id": "boneco-de-palha",
      "nome": "Boneco de Palha (Ressonância)",
      "descricao": "Dano remoto ao acertar/marcar um prego no inimigo; curta, média e longa distância.",
      "efeito": { "alcances": ["curta", "media", "longa"], "requer_marca_prego": true }
    }
  ]
}
EOF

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