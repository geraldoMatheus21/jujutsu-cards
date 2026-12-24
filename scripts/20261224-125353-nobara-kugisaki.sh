#!/usr/bin/env bash
# task-4 — 03-nobara-kugisaki-morte-feto.json + commit
set -euo pipefail

ROOT="${1:-.}"
CHAR_DIR="$ROOT/data/characters"
mkdir -p "$CHAR_DIR"

cat > "$CHAR_DIR/03-nobara-kugisaki-morte-feto.json" <<'EOF'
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

cd "$ROOT"
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "ERRO: '$ROOT' não é repo git" >&2; exit 1; }
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH' (spec pede 'main')" >&2

FILE="data/characters/03-nobara-kugisaki-morte-feto.json"
[ -f "$FILE" ] || { echo "FALTANDO: $FILE" >&2; exit 1; }

git add "$FILE"
if git diff --cached --quiet; then
  echo "OK: task-4 — nada pra commitar (já em dia)"
  exit 0
fi

git commit -m "seed(jujutsu-cards): task-4 — ficha 03 Nobara Kugisaki

- data/characters/03-nobara-kugisaki-morte-feto.json: 11 slots + martelo + deck
  pregos-e-boneco + skills Atirar Prego, Grampo e Boneco de Palha (regra de
  bloqueio: prego sem EA não ativa Grampo)."

echo "OK: task-4 — commit $(git rev-parse --short HEAD) @ $BRANCH"