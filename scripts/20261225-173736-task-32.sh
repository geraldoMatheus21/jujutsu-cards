#!/usr/bin/env bash
# task-32-write.sh — cria data/decks/shikigamis-seed.json
set -euo pipefail

echo "==> task-32-write: decks/shikigamis-seed.json"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/decks/shikigamis-seed.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "deck": "shikigamis-seed",
  "nome": "Shikigamis — Dez Sombras (Seed)",
  "versao": "1.0.0",
  "tipo": "deck_tokens",
  "owner": "megumi-fushiguro-morte-feto",
  "regra": "Shikigamis são tokens de deck (não fichas). Não têm estado_ea_switch próprio; dependem do switch e da barra de EA do invocador (ver rules-global.shikigamis).",
  "tokens": [
    {
      "id": "sh-cao-divino",
      "nome": "Cão Divino",
      "subtipo": "dez_sombras",
      "descricao": "Par de cães espirituais — Guepardo (branco) e Negro (preto). Rastreamento e pressão.",
      "pv_token": 20,
      "def_token": 2,
      "dano_base": 6,
      "custo_invocacao_ea": 2,
      "custo_manutencao_ea_turno": 1,
      "penalidade_destruicao": {
        "tipo": "reciclagem",
        "perda_ea": 0,
        "trava_turnos": 0,
        "nota": "Destruição devolve ao ciclo/reserva do deck sem penalidade extra."
      }
    },
    {
      "id": "sh-nue",
      "nome": "Nue",
      "subtipo": "dez_sombras",
      "descricao": "Corvo/trovão alado. Mobilidade aérea, ataque elétrico, transporte do invocador.",
      "pv_token": 12,
      "def_token": 1,
      "dano_base": 4,
      "custo_invocacao_ea": 3,
      "custo_manutencao_ea_turno": 1,
      "penalidade_destruicao": {
        "tipo": "custo_dobrado",
        "perda_ea": 0,
        "trava_turnos": 1,
        "nota": "Próxima re-invocação custa o dobro de EA por 1 turno."
      }
    },
    {
      "id": "sh-sapo",
      "nome": "Sapo (Gama)",
      "subtipo": "dez_sombras",
      "descricao": "Sapo gigante. Engole inimigos, imobiliza e protege o invocador.",
      "pv_token": 18,
      "def_token": 3,
      "dano_base": 3,
      "custo_invocacao_ea": 2,
      "custo_manutencao_ea_turno": 1,
      "penalidade_destruicao": {
        "tipo": "perda_ea",
        "perda_ea": 5,
        "trava_turnos": 0,
        "nota": "Destruição drena 5 EA do invocador."
      }
    },
    {
      "id": "sh-orochi",
      "nome": "Orochi",
      "subtipo": "dez_sombras",
      "descricao": "Serpente gigantesca. Devastação em área, controle e dano alto.",
      "pv_token": 30,
      "def_token": 4,
      "dano_base": 8,
      "custo_invocacao_ea": 5,
      "custo_manutencao_ea_turno": 2,
      "penalidade_destruicao": {
        "tipo": "perda_ea_trava",
        "perda_ea": 10,
        "trava_turnos": 2,
        "nota": "Destruição drena 10 EA do invocador e trava re-invocação por 2 turnos."
      }
    }
  ],
  "meta": {
    "origem": "Dez Sombras — Megumi Fushiguro",
    "total_tokens": 4,
    "invocador_padrao": "megumi-fushiguro-morte-feto"
  }
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"