#!/usr/bin/env bash
# task-5-write.sh — cria data/characters/04-kento-nanami-morte-feto.json
set -euo pipefail

echo "==> task-5-write: ficha 04 (Kento Nanami)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/characters/04-kento-nanami-morte-feto.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "id": "kento-nanami-morte-feto",
  "name": "Kento Nanami",
  "arc": "A Morte do Feto Amaldiçoado",
  "schema_slots": {
    "1_grau": "1º Grau",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 40,
    "4_ea_base": 90,
    "5_def_base": 7,
    "6_atk_base": 8,
    "7_manipulacao_ea": "1º Grau",
    "8_vocacao": ["Artes Marciais", "Técnica Inata"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": "lamina-cega-em-pano",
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
  "skills": [
    {
      "id": "proporcao-7-3",
      "nome": "Proporção 7:3",
      "descricao": "Ponto fraco em 7:3 do alvo; golpe crítico ao acertar a proporção.",
      "efeito": { "ponto_fraco": [7, 3] }
    },
    {
      "id": "hora-extra-restricao",
      "nome": "Hora Extra / Restrição",
      "descricao": "Ativa modo de restrição; bônus de ataque durante a janela ativa.",
      "efeito": { "modo_restricao": true }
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