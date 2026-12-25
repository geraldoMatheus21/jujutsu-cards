#!/usr/bin/env bash
# task-31-write.sh — atualiza data/config/rules-global.json
# Popula cartas.tipos.condicao com 5 cartas de condição/evento
set -euo pipefail

echo "==> task-31-write: rules-global.json (+5 cartas de condição)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/data/config/rules-global.json"

node -e '
const fs = require("fs");
const path = process.argv[1];
const data = JSON.parse(fs.readFileSync(path, "utf8"));

data.cartas.tipos.condicao = {
  exclusiva: false,
  distribuivel: true,
  quantidade_por_turno: 1,
  regra: "Cartas de condição aplicam efeitos contínuos de campo/estado. Resolução por turno, respeitando duracao_rodadas e condicoes_encerramento.",
  tipos_encerramento_validos: [
    "expiracao",
    "dano_critico_no_conjurador",
    "conjurador_nocauteado",
    "manutencao_nao_paga",
    "alvo_gasta_ea",
    "alvo_zera_ea",
    "conjurador_cancela"
  ],
  cartas: [
    {
      id: "c-nevoa-amaldicoada",
      nome: "Névoa Amaldiçoada",
      descricao: "Névoa densa de energia amaldiçoada encobre a arena.",
      duracao_rodadas: 3,
      modificadores_globais: {
        modificador_acerto_global: -0.20,
        modificador_alcance_casas: -1
      },
      condicoes_encerramento: ["expiracao", "dano_critico_no_conjurador"]
    },
    {
      id: "c-cortina-ocultacao",
      nome: "Cortina de Ocultação",
      descricao: "Cortina erguida sobre a área — protege quem está dentro, mas bloqueia detecção externa.",
      duracao_rodadas: 4,
      modificadores_globais: {
        reducao_dano_recebido: 0.30,
        deteccao_externa_bloqueada: true
      },
      condicoes_encerramento: ["expiracao", "conjurador_nocauteado"]
    },
    {
      id: "c-pressao-ea",
      nome: "Pressão de EA",
      descricao: "Pressão espiritual que torna técnicas mais custosas.",
      duracao_rodadas: 2,
      modificadores_globais: {
        modificador_custo_ea_global: 0.50
      },
      condicoes_encerramento: ["expiracao", "manutencao_nao_paga"],
      custo_manutencao_ea: 2
    },
    {
      id: "c-grilhao-amaldicoado",
      nome: "Grilhão Amaldiçoado",
      descricao: "Grilhões de energia prendem o alvo no lugar.",
      duracao_rodadas: 3,
      modificadores_globais: {
        modificador_mobilidade_casas: -2,
        modificador_esquiva: -0.15
      },
      condicoes_encerramento: ["expiracao", "alvo_gasta_ea"],
      custo_quebra_ea: 2
    },
    {
      id: "c-dreno-ea",
      nome: "Dreno de EA",
      descricao: "Campo que suga energia amaldiçoada continuamente.",
      duracao_rodadas: 4,
      modificadores_globais: {
        dreno_ea_por_turno: 5
      },
      condicoes_encerramento: ["expiracao", "alvo_zera_ea", "conjurador_cancela"],
      custo_manutencao_ea: 1
    }
  ]
};

data.version = "1.5.2";
fs.writeFileSync(path, JSON.stringify(data, null, 2) + "\n");
' "$FILE"

echo "OK: $FILE atualizado (condicao: 5 cartas)"