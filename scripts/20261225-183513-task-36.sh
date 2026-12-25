#!/usr/bin/env bash
# task-36-write.sh — cria src/engine/partida.ts
set -euo pipefail

echo "==> task-36-write: engine/partida.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/partida.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Máquina de estado de partida 1v1 — Jujutsu Cards (task 36).
 *
 * Orquestra o ciclo de vida completo:
 *   inicializarPartida(config, rng?)  → estado pronto na fase 'acao'
 *   executarAcaoPartida(partida, intencao, rng?) → ResultadoAcao
 *   avancarPartida(partida)           → avança uma fase
 *   avancarAteAcaoPartida(partida)    → avança até próxima janela de ação
 *   verificarTermino(partida)         → garante vencedor/encerrada em dia
 *   partidaEncerrada(partida)         → bool
 *   getVencedor(partida)              → IdJogador | null
 *
 * Iniciativa: d20 (rng injetável; empate → p1). Sem modificador de grau.
 *
 * Terminal conditions (verificarTermino, defensivo):
 *   - pv_atual <= 0 de qualquer jogador → encerrada=true, vencedor=oponente
 *   - status_torcer.estado === 'MORTO' → mesmo
 *   Unifica o que turno.ts (só Torcer) e acao.ts (só PV) checam separadamente.
 *   Guard por `partida.encerrada` evita duplicar log de vitória.
 */

import type {
  IdJogador,
  JogadorEstado,
  LogEntry,
  PartidaConfig,
  PartidaEstado,
  IntencaoAcao,
  ResultadoAcao,
} from '../types/game';
import { oponenteDe } from '../types/game';
import { aplicarSwitch, type Personagem as PersonagemSwitch } from './switchEa';
import { embaralhar, type Carta, type Rng } from './deck';
import {
  avancarFase,
  avancarAteAcao,
  processarFaseInicio,
} from './turno';
import { resolverAcao } from './acao';

// ============================================================
// Construção de JogadorEstado a partir da ficha + deck
// ============================================================

function construirJogador(
  ficha: PartidaConfig['ficha_p1'],
  id: IdJogador,
  deck_cartas: Carta[],
  rng: Rng
): JogadorEstado {
  const estado_foguinho =
    ficha.schema_slots['11_estado_ea_switch'].default_state;

  const ficha_para_switch = {
    id: ficha.id,
    name: ficha.name,
    schema_slots: {
      '1_grau': ficha.schema_slots['1_grau'],
      '3_pv_base': ficha.schema_slots['3_pv_base'],
      '4_ea_base': ficha.schema_slots['4_ea_base'],
      '5_def_base': ficha.schema_slots['5_def_base'],
      '6_atk_base': ficha.schema_slots['6_atk_base'],
      '11_estado_ea_switch': ficha.schema_slots['11_estado_ea_switch'],
    },
    nivel_barreira: ficha.nivel_barreira,
    skills: ficha.skills.map((s) => ({ id: s.id })),
  } as unknown as PersonagemSwitch;

  const switch_res = aplicarSwitch(ficha_para_switch, estado_foguinho);

  return {
    id_jogador: id,
    ficha,
    pv_atual: switch_res.stats_efetivos.pv_base,
    pv_max: switch_res.stats_efetivos.pv_base,
    ea_atual: switch_res.stats_efetivos.ea_base,
    ea_max: switch_res.stats_efetivos.ea_base,
    estado_foguinho,
    stats_efetivos: switch_res.stats_efetivos,
    mugen_ativo: switch_res.mugen_ativo,
    custo_ea_mult: switch_res.custo_ea_mult,
    pregos_cravados: [],
    status_torcer: null,
    barreira: null,
    status_ativos: [],
    cartas_mao: [],
    pilha_compra: embaralhar(deck_cartas, rng),
    pilha_descarte: [],
    pacto_usado: ficha.pacto_vinculativo_usado,
    pacto_ativo: ficha.pacto_vinculativo_ativo,
    pacto_permanente: ficha.pacto_vinculativo_permanente ?? false,
  };
}

// ============================================================
// Verificação de término (defensiva, unificada)
// ============================================================

export function verificarTermino(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  for (const id of ['p1', 'p2'] as IdJogador[]) {
    const j = partida.jogadores[id];
    const morreu = j.pv_atual <= 0 || j.status_torcer?.estado === 'MORTO';
    if (morreu) {
      const vencedor: IdJogador = id === 'p1' ? 'p2' : 'p1';
      const log: LogEntry = {
        turno: partida.turno_atual,
        fase: partida.fase_atual,
        tipo: 'vitoria',
        mensagem: `${j.ficha.name} foi derrotado. ${partida.jogadores[vencedor].ficha.name} venceu.`,
        payload: { vencedor, causa: j.pv_atual <= 0 ? 'pv' : 'torcer' },
      };
      return {
        ...partida,
        vencedor,
        encerrada: true,
        log_combate: [...partida.log_combate, log],
      };
    }
  }

  return partida;
}

// ============================================================
// Inicialização de partida
// ============================================================

/**
 * Inicializa uma partida 1v1. Retorna estado pronto na fase `acao`
 * (inicio + compra já processados; turno_atual = 1; jogador_ativo definido
 * por iniciativa d20).
 */
export function inicializarPartida(
  config: PartidaConfig,
  rng: Rng = Math.random
): PartidaEstado {
  const { ficha_p1, ficha_p2, deck_p1 = [], deck_p2 = [] } = config;

  const p1 = construirJogador(ficha_p1, 'p1', deck_p1, rng);
  const p2 = construirJogador(ficha_p2, 'p2', deck_p2, rng);

  // Iniciativa: d20, empate → p1
  const d20_p1 = Math.floor(rng() * 20) + 1;
  const d20_p2 = Math.floor(rng() * 20) + 1;
  const vencedor_iniciativa: IdJogador = d20_p1 >= d20_p2 ? 'p1' : 'p2';

  const log_iniciativa: LogEntry = {
    turno: 1,
    fase: 'inicio',
    tipo: 'inicio_partida',
    mensagem: `${ficha_p1.name} vs ${ficha_p2.name} — iniciativa: ${vencedor_iniciativa} (p1=${d20_p1}, p2=${d20_p2})`,
    payload: { d20_p1, d20_p2, vencedor_iniciativa },
  };

  const estado_inicial: PartidaEstado = {
    id_partida: config.id_partida,
    turno_atual: 1,
    fase_atual: 'inicio',
    jogador_ativo: vencedor_iniciativa,
    oponente: oponenteDe(vencedor_iniciativa),
    jogadores: { p1, p2 },
    status_globais: [],
    log_combate: [log_iniciativa],
    vencedor: null,
    encerrada: false,
  };

  // Processa inicio do turno 1 e avança até a janela de ação
  let estado = processarFaseInicio(estado_inicial);
  estado = avancarAteAcao(estado);

  return verificarTermino(estado);
}

// ============================================================
// Avanço de partida
// ============================================================

/** Avança uma fase + verifica término. Congela se encerrada. */
export function avancarPartida(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;
  return verificarTermino(avancarFase(partida));
}

/**
 * Avança até a próxima janela de ação (`acao`) ou até encerrar.
 * Conveniência pra UI (task 40 — ArenaCombate).
 */
export function avancarAteAcaoPartida(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;
  return verificarTermino(avancarAteAcao(partida));
}

// ============================================================
// Execução de ação + término
// ============================================================

/**
 * Resolve uma intenção do jogador ativo + verifica término.
 * Não avança fase — caller chama `avancarPartida` depois.
 * Delega a lógica pesada a `resolverAcao` (task 35).
 */
export function executarAcaoPartida(
  partida: PartidaEstado,
  intencao: IntencaoAcao,
  rng: Rng = Math.random
): ResultadoAcao {
  const res = resolverAcao(partida, intencao, rng);
  if (!res.ok) return res;
  return {
    ...res,
    partida: verificarTermino(res.partida),
  };
}

// ============================================================
// Getters de conveniência
// ============================================================

export function partidaEncerrada(partida: PartidaEstado): boolean {
  return partida.encerrada;
}

export function getVencedor(partida: PartidaEstado): IdJogador | null {
  return partida.vencedor;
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