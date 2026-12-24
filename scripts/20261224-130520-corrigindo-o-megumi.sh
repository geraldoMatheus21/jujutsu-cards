#!/usr/bin/env bash
# task-3-write.sh — cria data/characters/02-megumi-fushiguro-morte-feto.json
set -euo pipefail

echo "==> task-3-write: ficha 02 (Megumi Fushiguro)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/characters/02-megumi-fushiguro-morte-feto.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "id": "megumi-fushiguro-morte-feto",
  "name": "Megumi Fushiguro",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "2º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 28,
    "4_ea_base": 70,
    "5_def_base": 4,
    "6_atk_base": 6,
    "7_manipulacao_ea": "2º Grau",
    "8_vocacao": ["Artes Marciais", "Mestre de Shikigami"],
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
  "nivel_barreira": 2,
  "skills": [
    {
      "id": "cortina-de-ocultacao",
      "nome": "Cortina de Ocultação",
      "descricao": "Ergue cortina sobre a área; aciona nivel_barreira: 2 (verde-esmeralda).",
      "efeito": { "nivel_barreira": 2 }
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