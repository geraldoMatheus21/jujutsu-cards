#!/usr/bin/env bash
# task-30-write.sh — atualiza data/config/rules-global.json
# Popula cartas.tipos.reacao com 6 cartas de reação
set -euo pipefail

echo "==> task-30-write: rules-global.json (+6 cartas de reação)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/config/rules-global.json"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

# Faz merge apenas no nó cartas.tipos.reacao — preserva o resto do arquivo.
# Usa node (já disponível no projeto Vite) para evitar sed frágil em JSON.
node -e '
const fs = require("fs");
const path = process.argv[1];
const data = JSON.parse(fs.readFileSync(path, "utf8"));

data.cartas.tipos.reacao = {
  exclusiva: false,
  distribuivel: true,
  quantidade_por_turno: 1,
  regra: "Cartas de reação podem ser usadas fora do turno ativo do jogador, no gatilho indicado.",
  gatilhos_validos: [
    "ao_receber_ataque_corpo_a_corpo",
    "ao_sofrer_tecnica_ea",
    "ao_quebrar_barreira"
  ],
  janelas_validas: ["reacao_imediata", "antes_do_dano", "apos_dano"],
  cartas: [
    {
      id: "r-esquiva-perfeita",
      nome: "Esquiva Perfeita",
      gatilho_ativacao: "ao_receber_ataque_corpo_a_corpo",
      custo_ea: 1,
      janela_oportunidade: "antes_do_dano",
      efeito_imediato: { tipo: "anula_ataque", descricao: "Anula completamente o ataque corpo-a-corpo." }
    },
    {
      id: "r-contra-golpe",
      nome: "Contra-Golpe",
      gatilho_ativacao: "ao_receber_ataque_corpo_a_corpo",
      custo_ea: 2,
      janela_oportunidade: "apos_dano",
      efeito_imediato: { tipo: "contra_ataque", percentual_dano_recebido: 0.50, descricao: "Devolve 50% do dano recebido ao atacante." }
    },
    {
      id: "r-escudo-ea",
      nome: "Escudo de EA",
      gatilho_ativacao: "ao_sofrer_tecnica_ea",
      custo_ea: 2,
      janela_oportunidade: "antes_do_dano",
      efeito_imediato: { tipo: "reducao_percentual_dano", percentual: 0.40, descricao: "Reduz 40% do dano de técnica amaldiçoada." }
    },
    {
      id: "r-absorcao-ea",
      nome: "Absorção de EA",
      gatilho_ativacao: "ao_sofrer_tecnica_ea",
      custo_ea: 3,
      janela_oportunidade: "antes_do_dano",
      efeito_imediato: { tipo: "absorcao", valor_maximo: 15, converte_para_ea: true, descricao: "Absorve até 15 de dano de EA e recupera como EA." }
    },
    {
      id: "r-recuo-tatico",
      nome: "Recuo Tático",
      gatilho_ativacao: "ao_receber_ataque_corpo_a_corpo",
      custo_ea: 1,
      janela_oportunidade: "antes_do_dano",
      efeito_imediato: { tipo: "esquiva_com_movimento", casas: 3, descricao: "Esquiva e recua 3 casas." }
    },
    {
      id: "r-reconstruir-barreira",
      nome: "Reconstruir Barreira",
      gatilho_ativacao: "ao_quebrar_barreira",
      custo_ea: 3,
      janela_oportunidade: "apos_dano",
      efeito_imediato: { tipo: "restaura_barreira", percentual: 0.50, descricao: "Restaura 50% do HP original da barreira quebrada." }
    }
  ]
};

data.version = "1.5.1";
fs.writeFileSync(path, JSON.stringify(data, null, 2) + "\n");
' "$FILE"

echo "OK: $FILE atualizado (reacao: 6 cartas)"