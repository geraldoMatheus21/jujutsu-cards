#!/usr/bin/env bash
# task-15-write.sh — atualiza data/characters/01-yuji-itadori-morte-feto.json
# Resolve pending_tasks "revisar-carta-da-faca" (regra revisada na task 14)
set -euo pipefail

echo "==> task-15-write: ficha 01 (Yuji) — resolve pendência da faca"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/characters/01-yuji-itadori-morte-feto.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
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
  "skills": []
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "AVISO: atualizando $FILE (diff abaixo; git preserva versão anterior)" >&2
  diff -u "$FILE" "$TMP" >&2 || true
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE atualizado"