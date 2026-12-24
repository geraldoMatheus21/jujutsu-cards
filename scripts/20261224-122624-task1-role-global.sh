#!/usr/bin/env bash
# task-1 — cria diretórios e escreve rules-global.json
set -euo pipefail

ROOT="${1:-.}"
CHAR_DIR="$ROOT/data/characters"
DECK_DIR="$ROOT/data/decks"
CONF_DIR="$ROOT/data/config"
ASSETS_DIR="$ROOT/assets"

mkdir -p "$CHAR_DIR" "$DECK_DIR" "$CONF_DIR" "$ASSETS_DIR"

cat > "$CONF_DIR/rules-global.json" <<'EOF'
{
  "version": "1.0.0",
  "nome": "Jujutsu Kaisen RPG — Regras Globais",
  "arc": "A Morte do Feto Amaldiçoado",
  "tabelas": {
    "graus": {
      "3º Grau": {
        "pv_base": [20, 24],
        "ea_base": [30, 45],
        "def_base": [2, 3],
        "atk_base": [4, 5],
        "switch_ea_mult": 1.25
      },
      "2º Grau": {
        "pv_base": [26, 32],
        "ea_base": [50, 75],
        "def_base": [4, 5],
        "atk_base": [5, 7],
        "switch_ea_mult": 1.35
      },
      "1º Grau": {
        "pv_base": [36, 44],
        "ea_base": [60, 110],
        "def_base": [6, 8],
        "atk_base": [7, 9],
        "switch_ea_mult": 1.50
      },
      "Especial": {
        "pv_base": [70, 90],
        "ea_base": [200, 300],
        "def_base": [12, 15],
        "atk_base": [14, 18],
        "switch_ea_mult": 1.80,
        "flags": ["mugen_no_gojo"]
      }
    }
  },
  "ajustes_vocacao": {
    "Artes Marciais": {
      "efeito": "teto",
      "alvos": ["atk_base", "def_base"]
    },
    "Feitiço": {
      "efeito": "teto",
      "alvos": ["ea_base"]
    },
    "Técnica Inata": {
      "efeito": "teto",
      "alvos": ["ea_base"]
    },
    "Esquiva": {
      "efeito": "prioriza_evasao",
      "alvos": ["taso.mobilidade"],
      "nota": "sem inflar pv_base"
    },
    "Mestre de Shikigami": {
      "efeito": "reserva_ea",
      "alvos": ["ea_base"],
      "nota": "sustenta invocações na barra do invocador"
    }
  },
  "formulas": {
    "mitigacao": {
      "expressao": "dano_final = dano_bruto * (10 / (10 + def_atual))",
      "def_atual_inclui_switch": true,
      "camadas_adicionais": ["bloqueio", "escudo_tecnica"]
    },
    "switch_ea": {
      "off": "valores_base",
      "on": "valores_base * switch_ea_mult_do_grau",
      "campos_afetados": ["pv_base", "ea_base", "def_base", "atk_base"],
      "mugen_no_gojo": "liga escudo em camadas + reduz 40% do custo global de EA"
    },
    "mugen": {
      "reducao_custo_global": 0.40,
      "escudo_em_camadas": true,
      "auto_com_switch": true,
      "apenas_personagem": "satoru-gojo-primeira-temporada"
    }
  },
  "cores": {
    "delta_recurso": {
      "pv_ganho": "verde",
      "pv_perda": "vermelho",
      "ea_ganho": "azul-ciano",
      "ea_gasto": "roxo-indigo"
    },
    "nivel_barreira": {
      "0": { "nome": "Nenhuma", "cor": null, "descricao": "Inativo" },
      "1": { "nome": "Azul-claro", "cor": "#ADD8E6", "descricao": "Cortina básica" },
      "2": { "nome": "Verde-esmeralda", "cor": "#2ECC71", "descricao": "Cortina de ocultação / domínio incompleto" },
      "3": { "nome": "Âmbar/Dourado", "cor": "#FFBF00", "descricao": "Barreira refinada / domínio simples" },
      "4": { "nome": "Roxo/Carmesim", "cor": "#8B0000", "descricao": "Expansão de domínio completa" }
    }
  },
  "shikigamis": {
    "tipo": "token_deck",
    "tem_estado_ea_switch_proprio": false,
    "depende_de": "invocador",
    "ciclo_vida": {
      "recolher": "devolve ao ciclo/reserva do deck",
      "destruicao_forcada": "aplica penalidade/trava de re-invocação e devolve custo ao invocador"
    }
  }
}
EOF

echo "OK: task-1 — $CONF_DIR/rules-global.json"