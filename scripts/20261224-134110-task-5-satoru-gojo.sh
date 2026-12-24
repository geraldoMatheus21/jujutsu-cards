#!/usr/bin/env bash
# task-6-write.sh — cria data/characters/05-satoru-gojo-primeira-temporada.json
set -euo pipefail

echo "==> task-6-write: ficha 05 (Satoru Gojo)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/characters/05-satoru-gojo-primeira-temporada.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "id": "satoru-gojo-primeira-temporada",
  "name": "Satoru Gojo",
  "arc": "Primeira Temporada",
  "schema_slots": {
    "1_grau": "Especial",
    "2_categoria_taxonomica": ["Feiticeiro"],
    "3_pv_base": 80,
    "4_ea_base": 250,
    "5_def_base": 14,
    "6_atk_base": 16,
    "7_manipulacao_ea": "Especial",
    "8_vocacao": ["Feitiço", "Artes Marciais"],
    "9_inventario": {
      "weapon_slots": 1,
      "equipped_weapon": null,
      "deck_capacity": "padrao",
      "pending_tasks": ["padronizar-contador-turnos-azul-torcer"]
    },
    "10_removido": null,
    "11_estado_ea_switch": {
      "ui_control": "foguinho",
      "default_state": "OFF",
      "targets": ["TASO", "card"]
    }
  },
  "nivel_barreira": 4,
  "skills": [
    {
      "id": "rikugan",
      "nome": "Rikugan",
      "descricao": "Leitura e eficiência de técnica; otimiza custo de EA.",
      "efeito": { "eficiencia_ea": true }
    },
    {
      "id": "mugen",
      "nome": "Mugen / Infinito",
      "descricao": "Liga automaticamente com o 11_estado_ea_switch (sem intervalo de turno). Cria escudo de mitigação em camadas e reduz 40% de qualquer gasto de EA, feitiço ou ação enquanto ativo.",
      "efeito": {
        "auto_com_switch": true,
        "escudo_camadas": true,
        "custo_ea_mult": 0.60
      }
    },
    {
      "id": "azul",
      "nome": "Azul",
      "descricao": "Empurra o inimigo até 6 casas (respeitando o limite da barreira) ou puxa um inimigo a até 6 casas para a frente do Gojo.",
      "efeito": { "casas": 6, "modos": ["empurrar", "puxar"] }
    },
    {
      "id": "azul-super-avanco",
      "nome": "Azul — Super Avanço",
      "descricao": "Soco reforçado que ignora EA e causa dano alto direto na vitalidade, seguindo os golpes inatos de artes marciais no nível Especial.",
      "efeito": { "ignora_ea": true, "dano_vitalidade_direto": true, "nivel_especial": true }
    },
    {
      "id": "azul-torcer",
      "nome": "Azul — Torcer",
      "descricao": "Dano alto definido na mesa; alvo fica 4 rounds sem atacar — sem cura/reversão, morre após 3 rodadas.",
      "efeito": {
        "turnos_sem_atacar": 4,
        "morte_apos_rodadas": 3,
        "sem_cura": true,
        "pendencia": "padronizar-contador-turnos"
      }
    },
    {
      "id": "reversao-de-feitico",
      "nome": "Reversão de Feitiço",
      "descricao": "Cura/reversão de dano.",
      "efeito": { "cura": true }
    },
    {
      "id": "vermelho",
      "nome": "Vermelho",
      "descricao": "Custo equivalente à reversão; raio de dano alto + dano bônus em espíritos amaldiçoados (incluindo Choso e fetos das Pinturas da Morte).",
      "efeito": {
        "custo_equivalente": "reversao-de-feitico",
        "raio_dano_alto": true,
        "bonus_espiritos_amaldicoados": true
      }
    },
    {
      "id": "vazio-roxo",
      "nome": "Vazio Roxo",
      "descricao": "Junção de Azul + Vermelho; projétil em linha reta com alcance de 10 casas e dano elevado.",
      "efeito": { "composicao": ["azul", "vermelho"], "alcance_casas": 10 }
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