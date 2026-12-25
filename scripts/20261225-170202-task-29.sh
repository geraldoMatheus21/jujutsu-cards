#!/usr/bin/env bash
# task-29-write.sh — atualiza data/config/rules-global.json
# Preenche cartas.artes_marciais.artes com 4 artes x 4 técnicas (16 no total)
set -euo pipefail

echo "==> task-29-write: rules-global.json (+4 artes marciais x 4 técnicas)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/config/rules-global.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
{
  "version": "1.5.0",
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
  "nivel_luta": {
    "campo_ficha": "12_nivel_luta",
    "escala": ["4º Grau", "3º Grau", "2º Grau", "Semi-1º Grau", "1º Grau", "Especial", "Especial Calamidade"],
    "eficacia_mult": {
      "4º Grau": 1.10,
      "3º Grau": 1.25,
      "2º Grau": 1.35,
      "Semi-1º Grau": 1.42,
      "1º Grau": 1.50,
      "Especial": 1.80,
      "Especial Calamidade": 2.20
    },
    "regra": "[LEGADO] Escala de nível de luta usada por barreiraEncomendada.ts (task 20). Mantida intacta para retrocompatibilidade — não remover. A curva de combate (acerto + dano) vive em nivel_luta_curva."
  },
  "nivel_luta_curva": {
    "regra": "Curva de combate baseada em nivel_luta (1-5), independente do switch_ea_mult. multiplicador_acerto afeta a chance de acerto de golpes; multiplicador_dano afeta o dano base de artes marciais.",
    "niveis": {
      "1": { "multiplicador_acerto": 1.00, "multiplicador_dano": 1.00 },
      "2": { "multiplicador_acerto": 1.10, "multiplicador_dano": 1.15 },
      "3": { "multiplicador_acerto": 1.20, "multiplicador_dano": 1.30 },
      "4": { "multiplicador_acerto": 1.30, "multiplicador_dano": 1.45 },
      "5": { "multiplicador_acerto": 1.40, "multiplicador_dano": 1.60 }
    }
  },
  "cartas": {
    "tipos": {
      "arte_marcial": { "exclusiva": false, "distribuivel": true, "quantidade_por_turno": 3, "escala": "nivel_luta" },
      "esquiva": { "exclusiva": false, "distribuivel": true, "quantidade_por_turno": 3, "escala": "nivel_luta" },
      "ferramenta": { "exclusiva": false, "distribuivel": true, "dropavel": true, "quantidade_por_turno": 1 },
      "jujutsu": {
        "exclusiva": false, "distribuivel": true, "quantidade_por_turno": 1,
        "subtipos": {
          "barreira_simples": { "hp_escala": "nivel_feiticeiro" },
          "barreira_encomendada": { "hp_escala": "nivel_feiticeiro", "resistencia_formula": "nivel_ea + nivel_feiticeiro" },
          "aprimoramento": { "tipo_efeito": "status_buff_ea" }
        }
      },
      "reacao": { "exclusiva": false, "distribuivel": true, "quantidade_por_turno": 1, "nota": "pendente — golpe por golpe, será definido carta a carta" },
      "condicao": { "exclusiva": false, "distribuivel": true, "quantidade_por_turno": 1, "nota": "pendente — bloqueia poderes por eventos; detalhar depois" },
      "tecnica_inata": { "exclusiva": true, "distribuivel": false },
      "reversao": { "exclusiva": true, "distribuivel": false, "nota": "exclusiva pra quem tem, mas pode escolher qualquer alvo — inclui curar aliados" },
      "invocacao": {
        "exclusiva": true, "distribuivel": false,
        "subtipos": {
          "amuleto": { "nota": "não confeccionado ainda" },
          "dez_sombras": { "nota": "Megumi — não confeccionado ainda" },
          "rika": { "nota": "Yuta — não confeccionado ainda" }
        }
      },
      "dominio": { "exclusiva": true, "distribuivel": false }
    },
    "artes_marciais": {
      "regra": "4 artes marciais, cada uma com 4 técnicas. Eficácia escala com nivel_luta do feiticeiro.",
      "alcances_validos": ["corpo-a-corpo", "curta", "media", "longa"],
      "artes": [
        {
          "id": "punho-divergente",
          "nome": "Punho Divergente",
          "descricao": "Estilo baseado em impacto com energia amaldiçoada atrasada — assinatura de Yuji Itadori.",
          "tecnicas": [
            {
              "id": "pd-manji-kick",
              "nome": "Manji Kick",
              "custo_ea": 1,
              "modificador_acerto": 1.10,
              "modificador_dano": 1.20,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": null
            },
            {
              "id": "pd-golpe-duplo",
              "nome": "Golpe Duplo",
              "custo_ea": 2,
              "modificador_acerto": 1.15,
              "modificador_dano": 1.35,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": null
            },
            {
              "id": "pd-black-flash",
              "nome": "Black Flash",
              "custo_ea": 3,
              "modificador_acerto": 0.90,
              "modificador_dano": 2.00,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "critico_especial", "nota": "ignora parte da defesa do alvo" }
            },
            {
              "id": "pd-impacto-divergente",
              "nome": "Impacto Divergente",
              "custo_ea": 2,
              "modificador_acerto": 1.05,
              "modificador_dano": 1.50,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "dano_atrasado", "turnos": 1, "dano_percentual": 0.50 }
            }
          ]
        },
        {
          "id": "estilo-sombras",
          "nome": "Estilo das Sombras",
          "descricao": "Combate corpo-a-corpo sincronizado com shikigamis das Dez Sombras — assinatura de Megumi Fushiguro.",
          "tecnicas": [
            {
              "id": "es-passo-sombrio",
              "nome": "Passo Sombrio",
              "custo_ea": 1,
              "modificador_acerto": 1.20,
              "modificador_dano": 1.10,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "mobilidade", "casas": 2 }
            },
            {
              "id": "es-golpe-sombras",
              "nome": "Golpe das Sombras",
              "custo_ea": 2,
              "modificador_acerto": 1.15,
              "modificador_dano": 1.35,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "empurrao", "casas": 2 }
            },
            {
              "id": "es-lamina-sombra",
              "nome": "Lâmina de Sombra",
              "custo_ea": 2,
              "modificador_acerto": 1.10,
              "modificador_dano": 1.45,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "sangramento", "dano_por_turno": 3, "turnos": 2 }
            },
            {
              "id": "es-invocacao-apoio",
              "nome": "Invocação de Apoio",
              "custo_ea": 3,
              "modificador_acerto": 1.00,
              "modificador_dano": 1.25,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "invoca_shikigami", "shikigami_id": "dez-sombras-generico" }
            }
          ]
        },
        {
          "id": "karate-energia",
          "nome": "Karatê de Energia",
          "descricao": "Refinamento de golpes corpo-a-corpo com energia amaldiçoada — estilo acessível a feiticeiros de alto grau.",
          "tecnicas": [
            {
              "id": "ke-palma-ea",
              "nome": "Palma de EA",
              "custo_ea": 1,
              "modificador_acerto": 1.10,
              "modificador_dano": 1.15,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": null
            },
            {
              "id": "ke-chute-reforcado",
              "nome": "Chute Reforçado",
              "custo_ea": 2,
              "modificador_acerto": 1.15,
              "modificador_dano": 1.30,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": null
            },
            {
              "id": "ke-punho-concentrado",
              "nome": "Punho Concentrado",
              "custo_ea": 2,
              "modificador_acerto": 1.05,
              "modificador_dano": 1.45,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "critico_ponto_fraco" }
            },
            {
              "id": "ke-barragem-ea",
              "nome": "Barragem de EA",
              "custo_ea": 3,
              "modificador_acerto": 0.95,
              "modificador_dano": 1.55,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "atordoamento", "turnos": 1 }
            }
          ]
        },
        {
          "id": "combate-tatico",
          "nome": "Combate Tático Jujutsu",
          "descricao": "Estilo cirúrgico baseado em proporção, ponto fraco e controle de oportunidade — assinatura de Kento Nanami.",
          "tecnicas": [
            {
              "id": "ct-golpe-proporcional",
              "nome": "Golpe Proporcional",
              "custo_ea": 2,
              "modificador_acerto": 1.20,
              "modificador_dano": 1.30,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "ponto_fraco", "proporcao": [7, 3] }
            },
            {
              "id": "ct-corte-oportunidade",
              "nome": "Corte de Oportunidade",
              "custo_ea": 1,
              "modificador_acerto": 1.25,
              "modificador_dano": 1.15,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "contra_ataque", "bonus": 0.15 }
            },
            {
              "id": "ct-finta-estrategica",
              "nome": "Finta Estratégica",
              "custo_ea": 1,
              "modificador_acerto": 1.30,
              "modificador_dano": 1.10,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "evasao", "bonus": 0.20 }
            },
            {
              "id": "ct-finalizar-proporcao",
              "nome": "Finalizar Proporção",
              "custo_ea": 3,
              "modificador_acerto": 1.10,
              "modificador_dano": 1.60,
              "alcance": "corpo-a-corpo",
              "efeito_adicional": { "tipo": "critico_execucao", "condicao": "pv_alvo_abaixo_50pct" }
            }
          ]
        }
      ]
    },
    "distribuicao": {
      "regra": "Turno padrão: 3 cartas de arte_marcial/esquiva + 1 carta de outro tipo. Tipos exclusivos não entram na distribuição.",
      "por_turno": { "arte_marcial_ou_esquiva": 3, "outro_tipo": 1 }
    }
  },
  "barreira_encomendada": {
    "tipo_carta": "jujutsu",
    "subtipo": "barreira_encomendada",
    "hp_formula": "pv_base_do_feiticeiro * eficacia_mult[nivel_luta]",
    "resistencia_formula": "nivel_ea + nivel_feiticeiro",
    "nota": "Barreira com efeito (do anime). Resistência escala com EA + nível do feiticeiro; HP escala com o nível do feiticeiro."
  },
  "pacto_vinculativo": {
    "tipo_feiticeiro": true,
    "descricao": "Revela o feitiço, buffa levemente o feitiço e aumenta o status base da restrição congênita.",
    "uso_unico": true,
    "pode_ser_permanente": true,
    "flags_ficha": ["pacto_vinculativo_usado", "pacto_vinculativo_ativo"],
    "BUFF_FEITICO_MULT": 1.10,
    "BUFF_STATUS_RESTRICAO_MULT": 1.20,
    "ui": { "botao": "pacto_vinculativo", "local": "painel do player", "habilitado_apos_uso": false }
  },
  "itens": {
    "faca-amaldicoada": {
      "id": "faca-amaldicoada",
      "nome": "Faca Amaldiçoada",
      "tipo": "arma",
      "categoria": "ferramenta_amaldicoada",
      "tipo_carta": "ferramenta",
      "raridade": 2,
      "raridade_grau": "3º Grau",
      "descricao": "Faca com energia amaldiçoada sempre ativa. Não aumenta o alcance do personagem; o dano com EA é acima do normal (plano + multiplicador).",
      "efeito": {
        "energia_sempre_ativa": true,
        "nao_desligavel": true,
        "range_bonus": 0,
        "dano_ea_mult": 1.5,
        "dano_ea_flat": 3,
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