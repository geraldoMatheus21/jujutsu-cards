#!/usr/bin/env bash
# task-2 — 01-yuji-itadori-morte-feto.json
set -euo pipefail

ROOT="${1:-.}"
CHAR_DIR="$ROOT/data/characters"
mkdir -p "$CHAR_DIR"

cat > "$CHAR_DIR/01-yuji-itadori-morte-feto.json" <<'EOF'
{
  "id": "yuji-itadori-morte-feto",
  "name": "Yuji Itadori",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "1º Grau",
    "2_categoria_taxonomica": ["Feiticeiro", "Receptáculo"],
    "3_pv_base": 38,
    "4_ea_base": 60,
    "5_def_base": 6,
    "6_atk_base": 8,
    "7_manipulacao_ea": "Grau 1",
    "8_vocacao": ["Artes Marciais", "Esquiva"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": null,
      "deck_capacity": "padrao",
      "pending_tasks": ["revisar-carta-da-faca"]
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    }
  },
  "nivel_barreira": 0,
  "skills": []
}
EOF

echo "OK: task-2 — 01-yuji-itadori-morte-feto.json"