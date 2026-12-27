/**
 * Integrador tático — Jujutsu Cards (task 50a).
 * Camada de composição que amarra shikigami, condicao, reacao, skillsEspeciais.
 * Reação + flags de dano ficam pra 50b (precisa patch em acao.ts).
 */

import type {
  PartidaEstado, JogadorEstado, LogEntry, IntencaoAcao, ResultadoAcao,
} from '../types/game';

import {
  estadoShikigamiVazio, decrementarTravas as shikigamiDecrementarTravas,
  manutencaoTurno as shikigamiManutencao, invocar as shikigamiInvocar,
  type ShikigamiEstado, type ShikigamiSeed,
} from './shikigami';

import {
  estadoCondicaoVazio, aplicarInicioTurno as condicaoInicio,
  aplicarFimTurno as condicaoFim,
  type CondicaoEstado, type ContextoCondicao,
} from './condicao';

import { dispatcherInfo } from './skillsEspeciais';
import { empurrar, puxar, avancar, recuar } from './posicionamento';

export interface PartidaTatica extends PartidaEstado {
  shikigami?: ShikigamiEstado;
  condicao?: CondicaoEstado;
}

export interface IntegradorDeps {
  resolverAcao: (
    partida: PartidaEstado,
    intencao: IntencaoAcao,
    rng?: () => number
  ) => ResultadoAcao;
}

export interface ResultadoInicioTatico { partida: PartidaTatica; logs: LogEntry[]; }
export interface ResultadoAcaoTatico { partida: PartidaTatica; logs: LogEntry[]; resultado_acao: ResultadoAcao; }
export interface ResultadoFimTatico { partida: PartidaTatica; logs: LogEntry[]; }
export interface ResultadoTurnoTatico { partida: PartidaTatica; logs: LogEntry[]; resultado_acao?: ResultadoAcao; }

export function criarPartidaTatica(partida: PartidaEstado): PartidaTatica {
  return {
    ...partida,
    shikigami: estadoShikigamiVazio(),
    condicao: estadoCondicaoVazio(),
  };
}

function contextoCondicaoDe(partida: PartidaEstado): ContextoCondicao {
  return {
    partida_encerrada: partida.encerrada,
    pv_jogadores: {
      p1: partida.jogadores.p1.pv_atual,
      p2: partida.jogadores.p2.pv_atual,
    },
    ea_jogadores: {
      p1: partida.jogadores.p1.ea_atual,
      p2: partida.jogadores.p2.ea_atual,
    },
    tem_barreira: {
      p1: partida.jogadores.p1.barreira !== null,
      p2: partida.jogadores.p2.barreira !== null,
    },
  };
}

export function executarInicioTurnoTatico(
  partida: PartidaTatica,
  seedsById: Record<string, ShikigamiSeed> = {}
): ResultadoInicioTatico {
  const logs: LogEntry[] = [];
  const ativo_id = partida.jogador_ativo;

  const cond_atual = partida.condicao ?? estadoCondicaoVazio();
  const ctx_cond = contextoCondicaoDe(partida);
  const res_cond = condicaoInicio(cond_atual, ctx_cond);
  for (const r of res_cond.removidas) {
    logs.push({
      turno: partida.turno_atual, fase: 'inicio', tipo: 'status',
      mensagem: `Condição quebrada: ${r.nome}`,
    });
  }

  const shik_atual = partida.shikigami ?? estadoShikigamiVazio();
  const shik_sem_trava = shikigamiDecrementarTravas(shik_atual);
  const ativo = partida.jogadores[ativo_id];
  const res_manut = shikigamiManutencao(ativo, shik_sem_trava, seedsById);

  let partida_pos: PartidaTatica = {
    ...partida, condicao: res_cond.estado, shikigami: res_manut.estado,
  };

  if (res_manut.ea_gasto > 0 || res_manut.destruidos.length > 0) {
    const ativo_pos: JogadorEstado = {
      ...ativo, ea_atual: res_manut.ea_invocador_depois,
    };
    partida_pos = {
      ...partida_pos,
      jogadores: { ...partida_pos.jogadores, [ativo_id]: ativo_pos },
    };
    logs.push({
      turno: partida.turno_atual, fase: 'inicio', tipo: 'ea_gasto',
      mensagem: `Manutenção Shikigami: -${res_manut.ea_gasto.toFixed(2)} EA`,
      autor: ativo_id,
      payload: { ea_gasto: res_manut.ea_gasto, destruidos: res_manut.destruidos.length },
    });
    for (const d of res_manut.destruidos) {
      logs.push({
        turno: partida.turno_atual, fase: 'inicio', tipo: 'status',
        mensagem: `Shikigami ${d.nome} destruído por falta de EA`,
        autor: ativo_id,
      });
    }
  }
  return { partida: partida_pos, logs };
}

export function executarFimTurnoTatico(partida: PartidaTatica): ResultadoFimTatico {
  const logs: LogEntry[] = [];
  const cond_atual = partida.condicao ?? estadoCondicaoVazio();
  const res = condicaoFim(cond_atual);
  for (const e of res.expiradas) {
    logs.push({
      turno: partida.turno_atual, fase: 'resolucao', tipo: 'status',
      mensagem: `Condição expirada: ${e.nome}`,
    });
  }
  return { partida: { ...partida, condicao: res.estado }, logs };
}

function tentarInvocarShikigami(
  partida: PartidaTatica,
  intencao: IntencaoAcao,
  seedsById: Record<string, ShikigamiSeed>
): ResultadoAcao | null {
  if (intencao.tipo !== 'tecnica') return null;
  const seed_id_raw = intencao.parametros?.shikigami_id;
  if (typeof seed_id_raw !== 'string' || !seed_id_raw) return null;

  const seed = seedsById[seed_id_raw];
  if (!seed) {
    return {
      ok: false, motivo: `shikigami_seed_nao_encontrado (${seed_id_raw})`,
      partida, logs: [],
    };
  }

  const ativo_id = partida.jogador_ativo;
  const ativo = partida.jogadores[ativo_id];
  const shik_est = partida.shikigami ?? estadoShikigamiVazio();
  const res = shikigamiInvocar(ativo, shik_est, seed);

  if (!res.ok || !res.token || res.ea_invocador_depois === undefined) {
    return {
      ok: false, motivo: res.motivo ?? 'shikigami_invocacao_falhou',
      partida, logs: [],
    };
  }

  const ativo_pos: JogadorEstado = { ...ativo, ea_atual: res.ea_invocador_depois };
  const partida_pos: PartidaTatica = {
    ...partida,
    jogadores: { ...partida.jogadores, [ativo_id]: ativo_pos },
    shikigami: res.estado,
  };

  const log_entry: LogEntry = {
    turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'acao',
    mensagem: `${ativo.ficha.name} invoca ${res.token.nome} (custo ${seed.custo_invocacao_ea} EA)`,
    autor: ativo_id,
    payload: {
      seed_id: seed.id, custo_ea: seed.custo_invocacao_ea,
      ea_restante: res.ea_invocador_depois,
    },
  };

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida_pos.log_combate, log_entry],
    },
    logs: [log_entry],
  };
}

function aplicarDeslocamentoSkill(
  partida: PartidaTatica,
  intencao: IntencaoAcao
): { partida: PartidaTatica; logs: LogEntry[] } {
  if (!intencao.carta_id) return { partida, logs: [] };
  const info = dispatcherInfo(intencao.carta_id);
  if (!info) return { partida, logs: [] };
  const spec = info.spec;
  if (!spec.deslocamento) return { partida, logs: [] };

  const dist_atual = partida.distancia ?? 1;
  const tipo_override = intencao.parametros?.deslocamento_tipo;
  const tipo =
    typeof tipo_override === 'string' ? tipo_override : spec.deslocamento.tipo;
  const casas = spec.deslocamento.casas;

  let nova = dist_atual;
  switch (tipo) {
    case 'empurrar': nova = empurrar(dist_atual, casas); break;
    case 'puxar': nova = puxar(dist_atual, casas); break;
    case 'avancar': nova = avancar(dist_atual, casas); break;
    case 'recuar': nova = recuar(dist_atual, casas); break;
    default: return { partida, logs: [] };
  }
  if (nova === dist_atual) return { partida, logs: [] };

  const entry: LogEntry = {
    turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'acao',
    mensagem: `${spec.nome}: deslocamento ${tipo} ${casas} casas (${dist_atual} → ${nova})`,
    autor: partida.jogador_ativo,
    payload: { tipo, casas, dist_antes: dist_atual, dist_depois: nova },
  };

  return {
    partida: {
      ...partida, distancia: nova,
      log_combate: [...partida.log_combate, entry],
    },
    logs: [entry],
  };
}

export function executarAcaoTatico(
  deps: IntegradorDeps,
  partida: PartidaTatica,
  intencao: IntencaoAcao,
  seedsById: Record<string, ShikigamiSeed> = {},
  rng: () => number = Math.random
): ResultadoAcaoTatico {
  const logs: LogEntry[] = [];
  let resultado_acao: ResultadoAcao;

  const invocacao = tentarInvocarShikigami(partida, intencao, seedsById);
  if (invocacao) {
    resultado_acao = invocacao;
  } else {
    resultado_acao = deps.resolverAcao(partida, intencao, rng);
  }

  let partida_pos: PartidaTatica = {
    ...partida,
    ...(resultado_acao.partida as PartidaTatica),
  };
  logs.push(...resultado_acao.logs);

  if (resultado_acao.ok) {
    const desl = aplicarDeslocamentoSkill(partida_pos, intencao);
    partida_pos = desl.partida;
    logs.push(...desl.logs);
  }

  return { partida: partida_pos, logs, resultado_acao };
}

export function executarTurnoTatico(
  deps: IntegradorDeps,
  partida: PartidaTatica,
  intencao: IntencaoAcao | null,
  seedsById: Record<string, ShikigamiSeed> = {},
  rng: () => number = Math.random
): ResultadoTurnoTatico {
  const logs: LogEntry[] = [];
  const inicio_res = executarInicioTurnoTatico(partida, seedsById);
  let partida_pos = inicio_res.partida;
  logs.push(...inicio_res.logs);

  if (partida_pos.encerrada) return { partida: partida_pos, logs };

  let resultado_acao: ResultadoAcao | undefined;
  if (intencao) {
    const acao_res = executarAcaoTatico(deps, partida_pos, intencao, seedsById, rng);
    partida_pos = acao_res.partida;
    logs.push(...acao_res.logs);
    resultado_acao = acao_res.resultado_acao;
    if (partida_pos.encerrada) return { partida: partida_pos, logs, resultado_acao };
  }

  const fim_res = executarFimTurnoTatico(partida_pos);
  partida_pos = fim_res.partida;
  logs.push(...fim_res.logs);

  return { partida: partida_pos, logs, resultado_acao };
}
