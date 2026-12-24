#!/usr/bin/env bash
set -euo pipefail

# Nuvem Espirituosa — receita: seed Jujutsu Cards (Morte do Feto)
# Executar na raiz do repo workspace/jujutsu-cards
#   ./seed-jujutsu-morte-feto.sh
# ou passando a raiz:
#   ./seed-jujutsu-morte-feto.sh /caminho/workspace/jujutsu-cards
#
# Idempotente: rodar N vezes produz o mesmo estado.
#
# ASSUNÇÃO — 11 slots por ficha:
#   id, nome, nome_completo, idade, escola, grau, tecnica_innata,
#   vida, energia_amaldicoada, ataque, defesa
#   + nivel_barreira (int) + skills (array<string>)

ROOT="${1:-.}"
CHAR_DIR="$ROOT/data/characters"
DECK_DIR="$ROOT/data/decks"
CONF_DIR="$ROOT/data/config"
ASSETS_DIR="$ROOT/assets"

SEED_ID="morte-do-feto-seed"

# 1) Estrutura -----------------------------------------------------------------
mkdir -p "$CHAR_DIR" "$DECK_DIR" "$CONF_DIR" "$ASSETS_DIR"

# 2) Regras globais ------------------------------------------------------------
cat > "$CONF_DIR/rules-global.json" <<'EOF'
{
  "version": "1.0.0",
  "nome": "Jujutsu Cards — Regras Globais",
  "energia_max": 10,
  "mao_inicial": 5,
  "tamanho_deck": 30,
  "barreira_min": 1,
  "barreira_max": 3,
  "turnos_limite": 20,
  "dano_base": 1,
  "modificadores": {
    "critico": 2.0,
    "fraqueza": 1.5,
    "resistencia": 0.5
  }
}
EOF

# 3) Fichas seed (Morte do Feto) ----------------------------------------------
cat > "$CHAR_DIR/01-yuji-itadori-morte-feto.json" <<'EOF'
{
  "id": "01-yuji-itadori-morte-feto",
  "nome": "Yuji Itadori",
  "nome_completo": "Yuji Itadori",
  "idade": 15,
  "escola": "Escola Técnica de Jujutsu de Tóquio",
  "grau": "Grau 4",
  "tecnica_innata": "Corpo Amaldiçoado (sem técnica inata)",
  "vida": 140,
  "energia_amaldicoada": 60,
  "ataque": 55,
  "defesa": 45,
  "nivel_barreira": 2,
  "skills": ["Punho Divergente", "Manji Kick", "Kokusen", "Black Flash"]
}
EOF

cat > "$CHAR_DIR/02-megumi-fushiguro-morte-feto.json" <<'EOF'
{
  "id": "02-megumi-fushiguro-morte-feto",
  "nome": "Megumi Fushiguro",
  "nome_completo": "Megumi Fushiguro",
  "idade": 15,
  "escola": "Escola Técnica de Jujutsu de Tóquio",
  "grau": "Grau 2",
  "tecnica_innata": "Técnicas das Dez Sombras",
  "vida": 110,
  "energia_amaldicoada": 80,
  "ataque": 40,
  "defesa": 35,
  "nivel_barreira": 2,
  "skills": ["Divine Dogs", "Nue", "Toad", "Rabbit Escape"]
}
EOF

cat > "$CHAR_DIR/03-nobara-kugisaki-morte-feto.json" <<'EOF'
{
  "id": "03-nobara-kugisaki-morte-feto",
  "nome": "Nobara Kugisaki",
  "nome_completo": "Nobara Kugisaki",
  "idade": 15,
  "escola": "Escola Técnica de Jujutsu de Tóquio",
  "grau": "Grau 3",
  "tecnica_innata": "Boneca de Palha",
  "vida": 95,
  "energia_amaldicoada": 70,
  "ataque": 45,
  "defesa": 30,
  "nivel_barreira": 1,
  "skills": ["Ressonância", "Hairpin", "Técnica da Boneca de Palha"]
}
EOF

cat > "$CHAR_DIR/04-nanami-kento-morte-feto.json" <<'EOF'
{
  "id": "04-nanami-kento-morte-feto",
  "nome": "Kento Nanami",
  "nome_completo": "Kento Nanami",
  "idade": 27,
  "escola": "Escola Técnica de Jujutsu de Tóquio",
  "grau": "Grau 1",
  "tecnica_innata": "Técnica do Rácio",
  "vida": 120,
  "energia_amaldicoada": 55,
  "ataque": 60,
  "defesa": 40,
  "nivel_barreira": 2,
  "skills": ["Rácio 7:3", "Colapso", "Ponto Fraco"]
}
EOF

cat > "$CHAR_DIR/05-gojo-satoru-morte-feto.json" <<'EOF'
{
  "id": "05-gojo-satoru-morte-feto",
  "nome": "Satoru Gojo",
  "nome_completo": "Satoru Gojo",
  "idade": 28,
  "escola": "Escola Técnica de Jujutsu de Tóquio",
  "grau": "Grau Especial",
  "tecnica_innata": "Ilimitado",
  "vida": 160,
  "energia_amaldicoada": 120,
  "ataque": 90,
  "defesa": 80,
  "nivel_barreira": 3,
  "skills": ["Infinito", "Azul", "Vermelho", "Vazio Roxo"]
}
EOF

# 4) Manifesto do deck (varre *-morte-feto.json -> idempotente) ---------------
MANIFEST="$DECK_DIR/${SEED_ID}-manifest.json"

entries=()
for f in "$CHAR_DIR"/*-morte-feto.json; do
  [ -e "$f" ] || continue
  base="$(basename "$f" .json)"
  nome="$(sed -n 's/.*"nome": *"\([^"]*\)".*/\1/p' "$f" | head -n1)"
  entries+=("    { \"id\": \"$base\", \"nome\": \"$nome\", \"file\": \"data/characters/$(basename "$f")\" }")
done

{
  echo '{'
  echo "  \"deck\": \"$SEED_ID\","
  echo '  "nome": "Morte do Feto — Seed",'
  echo '  "versao": "1.0.0",'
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
} > "$MANIFEST"

echo "OK: $ROOT"
echo "  regras:   $CONF_DIR/rules-global.json"
echo "  fichas:   $CHAR_DIR/0{1..5}-*-morte-feto.json"
echo "  manifesto: $MANIFEST"