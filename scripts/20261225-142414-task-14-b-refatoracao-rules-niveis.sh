#!/usr/bin/env bash
# task-14b-write.sh — atualiza data/config/rules-global.json
# 7 tiers de raridade mapeados aos 7 graus; tabelas.graus ganha 4º Grau,
# Semi-1º Grau e Especial Calamidade (ranges interpolados/extrapolados).
# Faca permanece raridade 2 (agora = tier 3º Grau).
set -euo pipefail

echo "==> task-14b-write: rules-global.json (7 tiers + 3 graus novos)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/config/rules-global.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "version": "1.2.0",
  "nome": "Jujutsu Kaisen RPG — Regras Globais",
  "arc": "A Morte do Feto Amaldiçoado",
  "tabelas": {
    "graus": {
      "4º Grau": { "pv_base": [14, 18], "ea_base": [20, 30], "def_base": [1, 2], "atk_base": [2, 3], "switch_ea_mult": 1.10 },
      "3º Grau": { "pv_base": [20, 24], "ea_base": [30, 45], "def_base": [2, 3], "atk_base": [4, 5], "switch_ea_mult": 1.25 },
      "2º Grau": { "pv_base": [26, 32], "ea_base": [50, 75], "def_base": [4, 5], "atk_base": [5, 7], "switch_ea_mult": 1.35 },
      "Semi-1º Grau": { "pv_base": [32, 36], "ea_base": [75, 95], "def_base": [5, 6], "atk_base": [6, 8], "switch_ea_mult": 1.42 },
      "1º Grau": { "pv_base": [36, 44], "ea_base": [60, 110], "def_base": [6, 8], "atk_base": [7, 9], "switch_ea_mult": 1.50 },
      "Especial": { "pv_base": [70, 90], "ea_base": [200, 300], "def_base": [12, 15], "atk_base": [14, 18], "switch_ea_mult": 1.80, "flags": ["mugen_no_gojo"] },
      "Especial Calamidade": { "pv_base": [120, 200], "ea_base": [400, 600], "def_base": [22, 30], "atk_base": [24, 35], "switch_ea_mult": 2.20 }
    }
  },
  "ajustes_vocacao": {
    "Artes Marciais": { "efeito": "teto", "alvos": ["atk_base", "def_base"] },
    "Feitiço": { "efeito": "teto", "alvos": ["ea_base"] },
    "Técnica Inata": { "efeito": "teto", "alvos": ["ea_base"] },
    "Esquiva": { "efeito": "prioriza_evasao", "alvos": ["taso.mobilidade"], "nota": "sem inflar pv_base" },
    "Mestre de Shikigami": { "efeito": "reserva_ea", "alvos": ["ea_base"], "nota": "sustenta invocações na barra do invocador" }
  },
  "formulas": {
    "mitigacao": { "expressao": "dano_final = dano_bruto * (10 / (10 + def_atual))", "def_atual_inclui_switch": true, "camadas_adicionais": ["bloqueio", "escudo_tecnica"] },
    "switch_ea": { "off": "valores_base", "on": "valores_base * switch_ea_mult_do_grau", "campos_afetados": ["pv_base", "ea_base", "def_base", "atk_base"], "mugen_no_gojo": "liga escudo em camadas + reduz 40% do custo global de EA" },
    "mugen": { "reducao_custo_global": 0.40, "escudo_em_camadas": true, "auto_com_switch": true, "apenas_personagem": "satoru-gojo-primeira-temporada" }
  },
  "cores": {
    "delta_recurso": { "pv_ganho": "verde", "pv_perda": "vermelho", "ea_ganho": "azul-ciano", "ea_gasto": "roxo-indigo" },
    "nivel_barreira": {
      "0": { "nome": "Nenhuma", "cor": null, "descricao": "Inativo" },
      "1": { "nome": "Azul-claro", "cor": "#ADD8E6", "descricao": "Cortina básica" },
      "2": { "nome": "Verde-esmeralda", "cor": "#2ECC71", "descricao": "Cortina de ocultação / domínio incompleto" },
      "3": { "nome": "Âmbar/Dourado", "cor": "#FFBF00", "descricao": "Barreira refinada / domínio simples" },
      "4": { "nome": "Roxo/Carmesim", "cor": "#8B0000", "descricao": "Expansão de domínio completa" }
    }
  },
  "shikigamis": {
    "tipo": "token_deck", "tem_estado_ea_switch_proprio": false, "depende_de": "invocador",
    "ciclo_vida": { "recolher": "devolve ao ciclo/reserva do deck", "destruicao_forcada": "aplica penalidade/trava de re-invocação e devolve custo ao invocador" }
  },
  "ferramentas_amaldicoadas": {
    "regra": "Ferramentas amaldiçoadas têm energia amaldiçoada SEMPRE ATIVA. Não podem ser desligadas — não possuem estado_ea_switch próprio e são independentes do estado_ea_switch do personagem.",
    "energia_sempre_ativa": true,
    "nao_desligavel": true,
    "nao_tem_switch": true,
    "independente_do_switch_do_personagem": true
  },
  "raridade": {
    "niveis": {
      "1": { "nome": "4º Grau", "grau": "4º Grau" },
      "2": { "nome": "3º Grau", "grau": "3º Grau" },
      "3": { "nome": "2º Grau", "grau": "2º Grau" },
      "4": { "nome": "Semi-1º Grau", "grau": "Semi-1º Grau" },
      "5": { "nome": "1º Grau", "grau": "1º Grau" },
      "6": { "nome": "Especial", "grau": "Especial" },
      "7": { "nome": "Especial Calamidade", "grau": "Especial Calamidade" }
    },
    "regra": "Raridade = tier do grau do feiticeiro. Item de raridade N corresponde ao grau N (ex: raridade 2 = 3º Grau)."
  },
  "itens": {
    "faca-amaldicoada": {
      "id": "faca-amaldicoada",
      "nome": "Faca Amaldiçoada",
      "tipo": "arma",
      "categoria": "ferramenta_amaldicoada",
      "raridade": 2,
      "raridade_grau": "3º Grau",
      "descricao": "Faca com energia amaldiçoada sempre ativa. Não aumenta o alcance do personagem, mas o dano com EA é acima do normal.",
      "efeito": {
        "energia_sempre_ativa": true,
        "nao_desligavel": true,
        "range_bonus": 0,
        "dano_ea_mult": 1.5,
        "dano_ea_bonus": "acima_do_normal"
      }
    }
  }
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