#!/usr/bin/env bash
# task-3 — 02-megumi-fushiguro-morte-feto.json + commit
set -euo pipefail

ROOT="${1:-.}"
CHAR_DIR="$ROOT/data/characters"
mkdir -p "$CHAR_DIR"

cat > "$CHAR_DIR/02-megumi-fushiguro-morte-feto.json" <<'EOF'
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

# --- commit (idempotente) ---
cd "$ROOT"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "ERRO: '$ROOT' não é repo git" >&2; exit 1; }
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

FILE="data/characters/02-megumi-fushiguro-morte-feto.json"
[ -f "$FILE" ] || { echo "FALTANDO: $FILE" >&2; exit 1; }

git add "$FILE"
if git diff --cached --quiet; then
  echo "OK: task-3 — nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-3 — ficha 02 Megumi Fushiguro

- data/characters/02-megumi-fushiguro-morte-feto.json: 11 slots + nivel_barreira: 2
  (verde-esmeralda) + skill Cortina de Ocultação (efeito nivel_barreira: 2)."

echo "OK: task-3 — commit $(git rev-parse --short HEAD) @ $BRANCH"