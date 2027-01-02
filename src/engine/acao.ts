/**
 * Resolvedor unificado de ações — Jujutsu Cards (task 35).
 *
 * `resolverAcao(partida, intencao, rng?)` processa uma intenção do jogador
 * ativo (fase `acao`) e devolve `ResultadoAcao`:
 *
 *   - ok=true  → partida atualizada + logs detalhados de cada sub-etapa
 *   - ok=false → motivo explicando por que a ação não rodou
 *
 * Pipeline por ação:
 *   1. Valida fase (`acao`) + EA suficiente
 *   2. Debita EA (com custo_ea_mult do atacante — desconto Mugen automático)
 *   3. Rola acerto (d100 vs chance) — opcional por tipo
 *   4. Calcula dano bruto (atk × modificador_dano × mult_dano_nivel_luta)
 *   5. Delega mitigação ao `mitigarComSwitch` (barreira + armadura LoL)
 *   6. Deduz PV/barreira do alvo; checa morte
 *
 * Buffs do pacto são aplicados on-the-fly (getAtkEfetivo / getDefEfetiva /
 * getDanoTecnica) quando `pacto_ativo` — não muta `stats_efetivos`.
 *
 * `rng` injetável (default Math.random) para testes determinísticos.
 *
 * Ações implementadas: ataque_basico, arte_marcial, atirar_prego, grampo,
 * boneco_de_palha, usar_torcer, usar_barreira, ativar_pacto, passar.
 * Ações NÃO implementadas (retornam ok=false): esquiva, usar_item,
 * usar_reacao — dependem de dados/spec que ainda não temos.
 */

import type {
  IdJogador,
  JogadorEstado,
  PartidaEstado,
  LogEntry,
  IntencaoAcao,
  ResultadoAcao,
} from '../types/game';
import { automitigacaoAtiva, mitigarComSwitch, rolarDadoPotencia } from './mitigacao';
import { modificadoresAgregados, estadoCondicaoVazio } from './condicao';
import { specSkill } from './skillsEspeciais';
import { emAlcance } from './posicionamento';
import { hexDistance, emAlcanceHex, hexLoS, hexLine, deslocarHex } from './hexGrid';
import { criarBarreira, grauParaNivel } from './barreiraEncomendada';
import { aplicarTorcer } from './torcer';
import type { ShikigamiEstado } from './shikigami';
import {
  atirarPrego,
  grampo,
  bonecoDePalha,
  type EstadoAlvo,
} from './prego';
import {
  podeAtivar as pactoPodeAtivar,
  ativar as pactoAtivar,
  buffsPacto,
  type PersonagemPacto,
} from './pactoVinculativo';

type PartidaComShikigami = PartidaEstado & { shikigami?: ShikigamiEstado };
import rulesGlobal from '../../data/config/rules-global.json';

// ============================================================
// Constantes (placeholders para custos ainda não definidos em dados)
// ============================================================

const ACERTO_BASE = 0.75;
const CUSTO_TORCER_PADRAO = 5;
const CUSTO_BARREIRA_PADRAO = 4;
const DANO_BONECO_PCT = 0.50;
const CUSTO_TECNICA_PADRAO = 5;

// ============================================================
// Helpers de curva (nivel_luta_curva)
// ============================================================

interface CurvaNivel {
  multiplicador_acerto?: number;
  multiplicador_dano?: number;
}

function getCurvaNivel(nivel: number): CurvaNivel {
  const raw = (rulesGlobal as any)?.nivel_luta_curva?.niveis?.[String(nivel)];
  return (raw as CurvaNivel) ?? {};
}

function multAcertoNivel(nivel: number): number {
  return getCurvaNivel(nivel).multiplicador_acerto ?? 1.0;
}

function multDanoNivel(nivel: number): number {
  return getCurvaNivel(nivel).multiplicador_dano ?? 1.0;
}

function getNivelLuta(j: JogadorEstado): number {
  try {
    const grau = j.ficha.schema_slots['12_nivel_luta'];
    return Math.max(1, Math.min(5, grauParaNivel(grau)));
  } catch {
    return 1;
  }
}

// ============================================================
// Helpers de stats com pacto (buff on-the-fly)
// ============================================================

function getAtkEfetivo(j: JogadorEstado): number {
  const base = j.stats_efetivos.atk_base;
  if (j.pacto_ativo) {
    const b = buffsPacto();
    return base * b.status_restricao_mult;
  }
  return base;
}

function getDefEfetiva(j: JogadorEstado): number {
  const base = j.stats_efetivos.def_base;
  if (j.pacto_ativo) {
    const b = buffsPacto();
    return base * b.status_restricao_mult;
  }
  return base;
}

function getDanoTecnica(
  atacante: JogadorEstado,
  modificador_dano: number,
  nivel: number
): number {
  let d = atacante.stats_efetivos.atk_base * modificador_dano * multDanoNivel(nivel);
  if (atacante.pacto_ativo) {
    const b = buffsPacto();
    d *= b.feitico_mult;
  }
  return d;
}

// ============================================================
// Rolar acerto
// ============================================================

interface AcertoResult {
  acertou: boolean;
  chance: number;
  roll: number;
}

function rolarAcerto(
  modificador_acerto: number,
  nivel_luta: number,
  rng: () => number
): AcertoResult {
  const chance_bruta = ACERTO_BASE * modificador_acerto * multAcertoNivel(nivel_luta);
  const chance = Math.max(0.05, Math.min(0.95, chance_bruta));
  const roll = rng();
  return { acertou: roll < chance, chance, roll };
}

// ============================================================
// Busca de técnica no rules-global
// ============================================================

interface TecnicaArteMarcial {
  id: string;
  nome: string;
  custo_ea: number;
  modificador_acerto: number;
  modificador_dano: number;
  alcance: string;
  efeito_adicional: Record<string, unknown> | null;
}

function buscarTecnica(id: string): TecnicaArteMarcial | null {
  const artes =
    (rulesGlobal as any)?.cartas?.artes_marciais?.artes ?? [];
  for (const arte of artes) {
    for (const tec of arte?.tecnicas ?? []) {
      if (tec?.id === id) return tec as TecnicaArteMarcial;
    }
  }
  return null;
}

// ============================================================
// Log helpers
// ============================================================

function log(
  partida: PartidaEstado,
  logs: LogEntry[],
  entry: Omit<LogEntry, 'turno' | 'fase'>
): void {
  logs.push({
    turno: partida.turno_atual,
    fase: partida.fase_atual,
    ...entry,
  });
}

// ============================================================
// Aplicar dano ao alvo (barreira + armadura via mitigarComSwitch)
// ============================================================

/**
 * Aplica dano bruto ao alvo. Muta `logs` (empilha sub-etapas).
 * Retorna `PartidaEstado` com `alvo.pv_atual` e `alvo.barreira` atualizados,
 * `vencedor`/`encerrada` se o alvo morreu. NÃO toca em `log_combate` —
 * caller mergeia `logs` no fim.
 */
function aplicarDanoNoAlvo(
  partida: PartidaEstado,
  id_alvo: IdJogador,
  dano_bruto: number,
  logs: LogEntry[]
): PartidaEstado {
  const alvo = partida.jogadores[id_alvo];

  if (alvo.dominio_simples && alvo.dominio_simples.ativo && alvo.dominio_simples.carga >= 1) {
    logs.push({ turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'status', mensagem: `${alvo.ficha.name} está em Domínio Simples — dano anulado`, alvo: id_alvo });
    return partida;
  }

  const _cm = modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio()));
  const _rd = typeof _cm.reducao_dano_recebido === 'number' ? _cm.reducao_dano_recebido : 0;
  if (_rd > 0) dano_bruto = dano_bruto * (1 - _rd);

  const res = mitigarComSwitch({
    dano_bruto,
    def_base: getDefEfetiva(alvo),
    grau: alvo.ficha.schema_slots['1_grau'],
    switch_on: false, // stats_efetivos já contém o switch
    barreira: alvo.barreira,
  });

  log(partida, logs, {
    tipo: 'dano',
    mensagem: `Mitigação — bruto=${dano_bruto.toFixed(2)}, def_atual=${res.def_atual.toFixed(2)}, final=${res.dano_final.toFixed(2)}`,
    alvo: id_alvo,
    payload: {
      dano_bruto: dano_bruto,
      def_atual: res.def_atual,
      dano_apos_barreira: res.dano_apos_barreira,
      dano_final: res.dano_final,
      barreira_quebrada: res.barreira_quebrada,
      barreira_hp: res.barreira_resultante?.hp_atual ?? null,
    },
  });

  if (res.barreira_quebrada) {
    log(partida, logs, {
      tipo: 'barreira',
      mensagem: `Barreira de ${alvo.ficha.name} quebrou — gatilho ao_quebrar_barreira`,
      alvo: id_alvo,
      payload: { gatilho: 'ao_quebrar_barreira' },
    });
  }

  const novo_alvo: JogadorEstado = {
    ...alvo,
    barreira: res.barreira_resultante,
    pv_atual: Math.max(0, alvo.pv_atual - res.dano_final),
  };

  let vencedor = partida.vencedor;
  let encerrada = partida.encerrada;
  if (novo_alvo.pv_atual <= 0 && !encerrada) {
    const id_atacante = id_alvo === 'p1' ? 'p2' : 'p1';
    vencedor = id_atacante;
    encerrada = true;
    log(partida, logs, {
      tipo: 'vitoria',
      mensagem: `${alvo.ficha.name} foi derrotado. ${partida.jogadores[id_atacante].ficha.name} venceu!`,
      payload: { vencedor },
    });
  }

  return {
    ...partida,
    jogadores: { ...partida.jogadores, [id_alvo]: novo_alvo },
    vencedor,
    encerrada,
  };
}

// ============================================================
// Handlers por tipo de ação
// ============================================================

function acaoAtaqueBasico(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador,
  intencao: IntencaoAcao,
  rng: () => number
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  const comEa = Boolean(intencao.parametros?.com_ea);
  if (comEa && atacante.estado_foguinho !== 'ON') return { ok: false, motivo: 'energia_amaldicoada_desligada', partida, logs };

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} desfere ataque básico em ${alvo.ficha.name}`,
    autor: id_atacante,
    alvo: id_alvo,
  });

  const nivel = getNivelLuta(atacante);
  const { acertou, chance, roll } = rolarAcerto(1.0 + (modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_acerto_global ?? 0), nivel, rng);
  log(partida, logs, {
    tipo: 'acao',
    mensagem: `Acerto: roll=${roll.toFixed(2)} vs chance=${chance.toFixed(2)} → ${acertou ? 'ACERTOU' : 'ERROU'}`,
    autor: id_atacante,
    payload: { roll, chance, acertou },
  });

  if (!acertou) {
    return {
      ok: true,
      partida: { ...partida, log_combate: [...partida.log_combate, ...logs] },
      logs,
    };
  }

  let dano_bruto =
    atacante.ficha.id.toLowerCase().includes('megumi')
      ? getAtkEfetivo(atacante) * multDanoNivel(nivel) * 0.7
      : getAtkEfetivo(atacante) * multDanoNivel(nivel);
  if (comEa) {
    const d = rolarDadoPotencia(atacante.ficha.schema_slots['1_grau'], rng);
    dano_bruto = dano_bruto * d.pct;
    log(partida, logs, {
      tipo: 'acao',
      mensagem: `Dado de potencia (${atacante.ficha.schema_slots['1_grau']}): d${d.faces}=${d.face} -> x${d.pct}`,
      autor: id_atacante,
      alvo: id_alvo,
      payload: { face: d.face, faces: d.faces, pct: d.pct },
    });
  }
  const kkCfg = (rulesGlobal as any)?.kokusen ?? {};
  const kkProb = typeof kkCfg.prob === 'number' ? kkCfg.prob : 0.05;
  const kkMult = typeof kkCfg.mult_dano === 'number' ? kkCfg.mult_dano : 2.5;
  const kokusen = acertou && rng() < kkProb;
  if (kokusen) {
    dano_bruto = dano_bruto * kkMult;
    log(partida, logs, { tipo: 'acao', mensagem: `KOKUSEN! dano x${kkMult}`, autor: id_atacante, alvo: id_alvo, payload: { kokusen: true, mult: kkMult } });
  }
  let partida_pos = aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);
  if (kokusen) {
    const jk = partida_pos.jogadores[id_atacante];
    const ganho = Math.round(jk.ea_max * (typeof kkCfg.restaura_ea_pct === 'number' ? kkCfg.restaura_ea_pct : 0.1));
    partida_pos = { ...partida_pos, jogadores: { ...partida_pos.jogadores, [id_atacante]: { ...jk, ea_atual: Math.min(jk.ea_max, jk.ea_atual + ganho) } } };
  }

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoArteMarcial(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador,
  intencao: IntencaoAcao,
  rng: () => number
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];
  const comEa = Boolean(intencao.parametros?.com_ea);
  if (comEa && atacante.estado_foguinho !== 'ON') return { ok: false, motivo: 'energia_amaldicoada_desligada', partida, logs };

  if (!intencao.carta_id) {
    return { ok: false, motivo: 'carta_id_obrigatorio', partida, logs };
  }
  const carta = atacante.cartas_mao.find((c) => c.id === intencao.carta_id);
  if (!carta) {
    return { ok: false, motivo: 'carta_nao_esta_na_mao', partida, logs };
  }
  const tecnica = buscarTecnica(carta.id);
  if (!tecnica) {
    return { ok: false, motivo: `tecnica_nao_encontrada (${carta.id})`, partida, logs };
  }

  const sp = specSkill(tecnica.id);

  if (!emAlcance(tecnica.alcance, partida.distancia ?? 1)) {
    return { ok: false, motivo: `fora_de_alcance (${tecnica.alcance}, distância=${partida.distancia ?? 1})`, partida, logs };
  }

  const _cme = modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_custo_ea_global ?? 0;
  const custo = tecnica.custo_ea * atacante.custo_ea_mult * (1 + _cme);
  if (atacante.ea_atual < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)}, atual=${atacante.ea_atual.toFixed(2)})`,
      partida,
      logs,
    };
  }

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} usa "${tecnica.nome}" (${tecnica.alcance}) contra ${alvo.ficha.name}`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { custo_ea: custo, alcance: tecnica.alcance },
  });

  // Debita EA
  const atacante_pos: JogadorEstado = {
    ...atacante,
    ea_atual: Math.max(0, atacante.ea_atual - custo),
  };
  log(partida, logs, {
    tipo: 'ea_gasto',
    mensagem: `EA: -${custo.toFixed(2)} (atual=${atacante_pos.ea_atual.toFixed(2)})`,
    autor: id_atacante,
    payload: { custo, ea_restante: atacante_pos.ea_atual },
  });

  const nivel = getNivelLuta(atacante);
  const { acertou, chance, roll } = rolarAcerto(
    tecnica.modificador_acerto + (modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_acerto_global ?? 0),
    nivel,
    rng
  );
  log(partida, logs, {
    tipo: 'acao',
    mensagem: `Acerto: roll=${roll.toFixed(2)} vs chance=${chance.toFixed(2)} → ${acertou ? 'ACERTOU' : 'ERROU'}`,
    autor: id_atacante,
    payload: { roll, chance, acertou },
  });

  let partida_pos: PartidaEstado = {
    ...partida,
    jogadores: { ...partida.jogadores, [id_atacante]: atacante_pos },
  };

  if (!acertou && !sp?.critico_garantido) {
    return {
      ok: true,
      partida: {
        ...partida_pos,
        log_combate: [...partida.log_combate, ...logs],
      },
      logs,
    };
  }

  let dano_bruto =
    getDanoTecnica(atacante_pos, tecnica.modificador_dano, nivel)
      * (sp?.crit_mult ?? 1)
      * (atacante.ficha.id.toLowerCase().includes('megumi') && tecnica.alcance === 'corpo-a-corpo' ? 0.7 : 1);
  if (comEa) {
    const d = rolarDadoPotencia(atacante.ficha.schema_slots['1_grau'], rng);
    dano_bruto = dano_bruto * d.pct;
    log(partida, logs, {
      tipo: 'acao',
      mensagem: `Dado de potencia (${atacante.ficha.schema_slots['1_grau']}): d${d.faces}=${d.face} -> x${d.pct}`,
      autor: id_atacante,
      alvo: id_alvo,
      payload: { face: d.face, faces: d.faces, pct: d.pct },
    });
  }
  const kkCfg2 = (rulesGlobal as any)?.kokusen ?? {};
  const kkProb2 = typeof kkCfg2.prob === 'number' ? kkCfg2.prob : 0.05;
  const kkMult2 = typeof kkCfg2.mult_dano === 'number' ? kkCfg2.mult_dano : 2.5;
  const kokusen2 = Math.random() < kkProb2;
  if (kokusen2) {
    dano_bruto = dano_bruto * kkMult2;
    log(partida, logs, { tipo: 'acao', mensagem: `KOKUSEN! dano x${kkMult2}`, autor: id_atacante, alvo: id_alvo, payload: { kokusen: true, mult: kkMult2 } });
  }
  partida_pos = aplicarDanoNoAlvo(partida_pos, id_alvo, dano_bruto, logs);

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoAtirarPrego(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador,
  intencao: IntencaoAcao,
  rng: () => number = Math.random
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  const com_ea = Boolean(intencao.parametros?.com_ea);
  if (com_ea && atacante.estado_foguinho !== 'ON') {
    return { ok: false, motivo: 'energia_amaldicoada_desligada', partida, logs };
  }
  const alcance = intencao.parametros?.alcance ?? 'casas';
  const shikigamiId = typeof intencao.parametros?.shikigami_id === 'string' ? intencao.parametros.shikigami_id : null;
  const distanciaReal = shikigamiId
    ? hexDistance((partida as any).posicao_hex?.[id_atacante] ?? { q: 0, r: 0 }, (partida as any).shikigami?.tokens?.find((t: { id: string }) => t.id === shikigamiId)?.posicao_hex ?? { q: 0, r: 0 })
    : (partida as any).distancia ?? 1;
  if (alcance !== 'casas' || distanciaReal > 3) {
    return { ok: false, motivo: 'pregos_apenas_a_3_casas_ou_menos', partida, logs };
  }
  const acerto = Math.floor(rng() * 20) + 1;
  if (acerto < 10) {
    log(partida, logs, { tipo: 'prego', mensagem: `Prego errou (dado=${acerto}).`, autor: id_atacante, alvo: id_alvo });
    return { ok: false, motivo: 'prego_errou', partida: { ...partida, log_combate: [...partida.log_combate, ...logs] }, logs };
  }
  if (shikigamiId) {
    const token = (partida as any).shikigami?.tokens?.find((t: { id: string }) => t.id === shikigamiId);
    if (!token) return { ok: false, motivo: 'shikigami_nao_encontrado', partida, logs };
    const dano = atacante.stats_efetivos.atk_base;
    const mestreId = token.invocador as IdJogador;
    const mestre = partida.jogadores[mestreId];
    const mestrePos = { ...mestre, pv_atual: Math.max(0, mestre.pv_atual - dano) };
    const tokenPos = { ...token, pv_atual: Math.max(0, token.pv_atual - dano) };
    const partidaAtual = partida as PartidaComShikigami;
    const tokens = (partidaAtual.shikigami?.tokens ?? []).map((t) => t.id === shikigamiId ? tokenPos : t);
    log(partida, logs, { tipo: 'prego', mensagem: `Prego atingiu ${token.nome}; ${mestre.ficha.name} recebeu ${dano} de dano indireto.`, autor: id_atacante, alvo: mestreId, payload: { shikigami_id: shikigamiId, dano } });
    return {
      ok: true,
      partida: {
        ...partida,
        jogadores: { ...partida.jogadores, [mestreId]: mestrePos },
        log_combate: [...partida.log_combate, ...logs],
        ...(partidaAtual.shikigami ? { shikigami: { ...partidaAtual.shikigami, tokens } } : {}),
      } as PartidaEstado,
      logs,
    };
  }

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} atira prego ${com_ea ? 'COM' : 'SEM'} EA em ${alvo.ficha.name}`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { com_ea },
  });

  const estado_prego: EstadoAlvo = {
    alvo_id: id_alvo,
    pregos: alvo.pregos_cravados,
  };
  const res = atirarPrego(estado_prego, id_alvo, { com_ea });

  const novo_alvo: JogadorEstado = {
    ...alvo,
    pregos_cravados: res.estado.pregos,
  };

  log(partida, logs, {
    tipo: 'prego',
    mensagem: `Prego #${res.prego.id} cravado (EA=${res.prego.marcado_ea})`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { prego_id: res.prego.id, marcado_ea: res.prego.marcado_ea },
  });

  return {
    ok: true,
    partida: {
      ...partida,
      jogadores: { ...partida.jogadores, [id_alvo]: novo_alvo },
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoGrampo(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} aciona Grampo (Hairpin)`,
    autor: id_atacante,
    alvo: id_alvo,
  });

  const estado_prego: EstadoAlvo = {
    alvo_id: id_alvo,
    pregos: alvo.pregos_cravados,
  };
  const res = grampo(estado_prego);

  if (!res.ok) {
    log(partida, logs, {
      tipo: 'prego',
      mensagem: `Grampo bloqueado: ${res.motivo}`,
      autor: id_atacante,
      alvo: id_alvo,
      payload: { motivo: res.motivo ?? null },
    });
    return {
      ok: false,
      motivo: res.motivo ?? 'grampo_falhou',
      partida: { ...partida, log_combate: [...partida.log_combate, ...logs] },
      logs,
    };
  }

  log(partida, logs, {
    tipo: 'prego',
    mensagem: `Grampo detonou ${res.pregos_detonados} prego(s) com EA`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { pregos_detonados: res.pregos_detonados },
  });

  let dano_bruto =
    atacante.stats_efetivos.atk_base * res.pregos_detonados * 2;

  let partida_pos: PartidaEstado = {
    ...partida,
    jogadores: {
      ...partida.jogadores,
      [id_alvo]: { ...alvo, pregos_cravados: res.estado_pos.pregos },
    },
  };
  const kkCfg2 = (rulesGlobal as any)?.kokusen ?? {};
  const kkProb2 = typeof kkCfg2.prob === 'number' ? kkCfg2.prob : 0.05;
  const kkMult2 = typeof kkCfg2.mult_dano === 'number' ? kkCfg2.mult_dano : 2.5;
  const kokusen2 = Math.random() < kkProb2;
  if (kokusen2) {
    dano_bruto = dano_bruto * kkMult2;
    log(partida, logs, { tipo: 'acao', mensagem: `KOKUSEN! dano x${kkMult2}`, autor: id_atacante, alvo: id_alvo, payload: { kokusen: true, mult: kkMult2 } });
  }
  partida_pos = aplicarDanoNoAlvo(partida_pos, id_alvo, dano_bruto, logs);

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoBonecoDePalha(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador,
  intencao: IntencaoAcao,
  rng: () => number = Math.random
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  if (!atacante.ficha.id.toLowerCase().includes('nobara')) {
    return { ok: false, motivo: 'boneco_exclusivo_nobara', partida, logs };
  }
  const alcance_raw = intencao.parametros?.alcance;
  const alcance =
    typeof alcance_raw === 'string' ? alcance_raw : 'media';

  if (!emAlcance(alcance, (partida as any).distancia ?? 1)) {
    return { ok: false, motivo: `fora_de_alcance (${alcance})`, partida, logs };
  }

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} usa Boneco de Palha (alcance=${alcance})`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { alcance },
  });

  const estado_prego: EstadoAlvo = {
    alvo_id: id_alvo,
    pregos: alvo.pregos_cravados,
  };

  let res;
  try {
    res = bonecoDePalha(estado_prego, alcance);
  } catch (e) {
    return {
      ok: false,
      motivo: `alcance_invalido (${alcance})`,
      partida,
      logs,
    };
  }

  if (!res.ok) {
    log(partida, logs, {
      tipo: 'prego',
      mensagem: `Boneco bloqueado: ${res.motivo}`,
      autor: id_atacante,
      alvo: id_alvo,
    });
    return {
      ok: false,
      motivo: res.motivo ?? 'boneco_falhou',
      partida: { ...partida, log_combate: [...partida.log_combate, ...logs] },
      logs,
    };
  }

  log(partida, logs, {
    tipo: 'prego',
    mensagem: `Boneco de Palha ativado (${res.pregos_marcados} prego(s) cravado(s))`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { pregos_marcados: res.pregos_marcados, alcance: res.alcance },
  });

  const acertou = Math.floor(rng() * 20) + 1 >= 10;
  if (!acertou) {
    log(partida, logs, { tipo: 'prego', mensagem: 'Ressonância falhou no dado.', autor: id_atacante, alvo: id_alvo });
    return { ok: false, motivo: 'ressonancia_falhou', partida: { ...partida, log_combate: [...partida.log_combate, ...logs] }, logs };
  }

  const dano_bruto = atacante.stats_efetivos.atk_base * DANO_BONECO_PCT * 1.5 + 3;
  const shikigamiAlvo = (partida as any).shikigami?.tokens?.find((t: { invocador: IdJogador }) => t.invocador === id_alvo);
  let partida_pos = shikigamiAlvo
    ? {
        ...partida,
        shikigami: {
          ...(partida as any).shikigami,
          tokens: (partida as any).shikigami.tokens.map((t: { id: string; pv_atual: number }) =>
            t.id === shikigamiAlvo.id ? { ...t, pv_atual: Math.max(0, t.pv_atual - dano_bruto) } : t
          ),
        },
        jogadores: {
          ...partida.jogadores,
          [id_alvo]: {
            ...alvo,
            pv_atual: Math.max(0, alvo.pv_atual - dano_bruto),
          },
        },
      }
    : aplicarDanoNoAlvo(partida, id_alvo, dano_bruto, logs);
  const alvo_pos = partida_pos.jogadores[id_alvo];
  log(partida_pos, logs, {
    tipo: 'dano',
    mensagem: shikigamiAlvo
      ? `Ressonância atingiu ${shikigamiAlvo.nome} e causou ${dano_bruto} de dano direto na alma de ${alvo.ficha.name}.`
      : `Ressonância causou ${dano_bruto} de dano direto na alma de ${alvo.ficha.name}.`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { dano: dano_bruto, shikigami_id: shikigamiAlvo?.id ?? null },
  });
  partida_pos = {
    ...partida_pos,
    jogadores: {
      ...partida_pos.jogadores,
      [id_alvo]: {
        ...alvo_pos,
        status_ativos: [
          ...alvo_pos.status_ativos,
          { id_carta: 'ressonancia-paralisia', nome: 'Paralisado por Ressonância', conjurador: id_atacante, duracao_restante: 1, modificadores: {} },
        ],
      },
    },
  };

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoUsarTorcer(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  const custo = CUSTO_TORCER_PADRAO * atacante.custo_ea_mult;
  if (atacante.ea_atual < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)})`,
      partida,
      logs,
    };
  }

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} usa Azul — Torcer em ${alvo.ficha.name}`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { custo_ea: custo },
  });

  const skill_torcer = atacante.ficha.skills.find(
    (s) => s.id === 'azul-torcer'
  );
  const efeito = (skill_torcer?.efeito ?? {}) as {
    turnos_sem_atacar?: number;
    morte_apos_rodadas?: number;
    sem_cura?: boolean;
  };

  const novo_status = aplicarTorcer(id_alvo, partida.turno_atual, efeito);
  const novo_alvo: JogadorEstado = {
    ...alvo,
    status_torcer: novo_status,
  };
  const atacante_pos: JogadorEstado = {
    ...atacante,
    ea_atual: Math.max(0, atacante.ea_atual - custo),
  };

  log(partida, logs, {
    tipo: 'torcer',
    mensagem: `Torcer aplicado: ${novo_status.turnos_sem_atacar_restantes} turnos sem atacar, ${novo_status.rodadas_ate_morte_restantes} rodadas até morte`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: {
      rodadas_ate_morte: novo_status.rodadas_ate_morte_restantes,
      turnos_sem_atacar: novo_status.turnos_sem_atacar_restantes,
      sem_cura: novo_status.efeito_original.sem_cura ?? false,
    },
  });

  return {
    ok: true,
    partida: {
      ...partida,
      jogadores: {
        ...partida.jogadores,
        [id_atacante]: atacante_pos,
        [id_alvo]: novo_alvo,
      },
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoUsarBarreira(
  partida: PartidaEstado,
  id_atacante: IdJogador
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const logs: LogEntry[] = [];

  const custo = CUSTO_BARREIRA_PADRAO * atacante.custo_ea_mult;
  if (atacante.estado_foguinho !== 'ON') {
    return {
      ok: false,
      motivo: 'energia_amaldicoada_desligada',
      partida,
      logs,
    };
  }
  if (atacante.ea_atual < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)})`,
      partida,
      logs,
    };
  }

  const nova_barreira = criarBarreira({
    id: atacante.ficha.id,
    name: atacante.ficha.name,
    schema_slots: {
      '1_grau': atacante.ficha.schema_slots['1_grau'],
      '3_pv_base': atacante.ficha.schema_slots['3_pv_base'],
      '4_ea_base': atacante.ficha.schema_slots['4_ea_base'],
      '7_manipulacao_ea': atacante.ficha.schema_slots['7_manipulacao_ea'],
      '12_nivel_luta': atacante.ficha.schema_slots['12_nivel_luta'],
    },
  });

  const atacante_pos: JogadorEstado = {
    ...atacante,
    ea_atual: Math.max(0, atacante.ea_atual - custo),
    barreira: nova_barreira,
  };

  log(partida, logs, {
    tipo: 'barreira',
    mensagem: `${atacante.ficha.name}: “Emerja das trevas, ilumine a escuridão, purifique aquilo que é impuro.” — Barreira Encomendada (HP=${nova_barreira.hp_max.toFixed(2)}, resistência=${nova_barreira.resistencia})`,
    autor: id_atacante,
    payload: {
      hp_max: nova_barreira.hp_max,
      resistencia: nova_barreira.resistencia,
      custo_ea: custo,
    },
  });

  return {
    ok: true,
    partida: {
      ...partida,
      jogadores: { ...partida.jogadores, [id_atacante]: atacante_pos },
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoAtivarPacto(
  partida: PartidaEstado,
  id_atacante: IdJogador
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const logs: LogEntry[] = [];

  const pacto_p: PersonagemPacto = {
    id: atacante.ficha.id,
    name: atacante.ficha.name,
    schema_slots: {
      '2_categoria_taxonomica': atacante.ficha.schema_slots['2_categoria_taxonomica'],
    },
    skills: atacante.ficha.skills.map((s) => ({ id: s.id })),
    pacto_vinculativo_usado: atacante.pacto_usado,
    pacto_vinculativo_ativo: atacante.pacto_ativo,
    pacto_vinculativo_permanente: atacante.pacto_permanente,
  };

  if (!pactoPodeAtivar(pacto_p)) {
    return {
      ok: false,
      motivo: 'pacto_nao_elegivel_ou_ja_usado',
      partida,
      logs,
    };
  }

  const res = pactoAtivar(pacto_p);
  const atacante_pos: JogadorEstado = {
    ...atacante,
    pacto_usado: true,
    pacto_ativo: true,
    pacto_permanente: res.permanente,
  };

  log(partida, logs, {
    tipo: 'pacto',
    mensagem: `${atacante.ficha.name} ativou Pacto Vinculativo (permanente=${res.permanente})`,
    autor: id_atacante,
    payload: {
      permanente: res.permanente,
      feitico_mult: res.buffs.feitico_mult,
      status_restricao_mult: res.buffs.status_restricao_mult,
    },
  });

  return {
    ok: true,
    partida: {
      ...partida,
      jogadores: { ...partida.jogadores, [id_atacante]: atacante_pos },
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

function acaoPassar(
  partida: PartidaEstado,
  id_atacante: IdJogador
): ResultadoAcao {
  const logs: LogEntry[] = [];
  const atacante = partida.jogadores[id_atacante];

  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} passou a vez`,
    autor: id_atacante,
  });

  return {
    ok: true,
    partida: {
      ...partida,
      log_combate: [...partida.log_combate, ...logs],
    },
    logs,
  };
}

// ============================================================
function acaoTecnica(
  partida: PartidaEstado,
  id_atacante: IdJogador,
  id_alvo: IdJogador,
  intencao: IntencaoAcao
): ResultadoAcao {
  const atacante = partida.jogadores[id_atacante];
  const alvo = partida.jogadores[id_alvo];
  const logs: LogEntry[] = [];

  // Slot 01 — contrato: ator do turno + localizar a técnica (ficha -> mão -> spec)
  const ator = intencao.parametros?.ator_id;
  if (typeof ator === 'string' && ator !== id_atacante) {
    return { ok: false, motivo: 'fora_do_turno', partida, logs };
  }
  const skillId =
    intencao.carta_id ??
    (typeof intencao.parametros?.skill_id === 'string' ? intencao.parametros.skill_id : null);
  if (!skillId) return { ok: false, motivo: 'tecnica_sem_id', partida, logs };

  const daFicha = atacante.ficha.skills.find((s) => s.id === skillId) ?? null;
  const daMao = atacante.cartas_mao.find((c) => c.id === skillId) ?? null;
  const spec = specSkill(skillId);
  if (!daFicha && !daMao && !spec) {
    return { ok: false, motivo: `tecnica_nao_encontrada (${skillId})`, partida, logs };
  }
  const nome = daFicha?.nome ?? skillId;
  const efeito = (daFicha?.efeito ?? {}) as Record<string, unknown>;

  // Slot 02 — EA (com reduções ativas), alcance hex + LoS, alvo
  const cme =
    modificadoresAgregados((partida as any).condicao ?? estadoCondicaoVazio())
      .modificador_custo_ea_global ?? 0;
  const custoNom =
    typeof efeito.custo_ea === 'number' ? efeito.custo_ea : CUSTO_TECNICA_PADRAO;
  const custo = Math.max(0, custoNom * atacante.custo_ea_mult * (1 + cme));
  if (atacante.ea_atual < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)}, atual=${atacante.ea_atual.toFixed(2)})`,
      partida,
      logs,
    };
  }
  const alcance = typeof efeito.alcance === 'string' ? efeito.alcance : 'media';
  const pos = (partida as any).posicao_hex as
    | Record<IdJogador, { q: number; r: number }>
    | undefined;
  if (pos && pos[id_atacante] && pos[id_alvo]) {
    if (!emAlcanceHex(pos[id_atacante], pos[id_alvo], alcance)) {
      return { ok: false, motivo: `fora_de_alcance (${alcance})`, partida, logs };
    }
    if (!hexLoS(pos[id_atacante], pos[id_alvo], new Set<string>())) {
      return { ok: false, motivo: 'sem_linha_de_visao', partida, logs };
    }
  } else if (!emAlcance(alcance, partida.distancia ?? 1)) {
    return { ok: false, motivo: `fora_de_alcance (${alcance})`, partida, logs };
  }

  // Slot 03 — consome EA, aplica dano/deslocamento e loga
  const atacante_pos: JogadorEstado = {
    ...atacante,
    ea_atual: Math.max(0, atacante.ea_atual - custo),
  };
  log(partida, logs, {
    tipo: 'acao',
    mensagem: `${atacante.ficha.name} usa a técnica "${nome}" em ${alvo.ficha.name}`,
    autor: id_atacante,
    alvo: id_alvo,
    payload: { tecnica: skillId, custo_ea: custo, alcance },
  });
  log(partida, logs, {
    tipo: 'ea_gasto',
    mensagem: `EA: -${custo.toFixed(2)} (atual=${atacante_pos.ea_atual.toFixed(2)})`,
    autor: id_atacante,
    payload: { custo, ea_restante: atacante_pos.ea_atual },
  });

  let partida_pos: PartidaEstado = {
    ...partida,
    jogadores: { ...partida.jogadores, [id_atacante]: atacante_pos },
  };

  const desl = spec?.deslocamento;
  if (desl) {
    if (pos && pos[id_atacante] && pos[id_alvo]) {
      const linha = hexLine(pos[id_atacante], pos[id_alvo]);
      const passo = linha.length > 1
        ? { q: linha[1].q - pos[id_atacante].q, r: linha[1].r - pos[id_atacante].r }
        : { q: 1, r: 0 };
      const sinal = desl.tipo === 'puxar' || desl.tipo === 'recuar' ? -1 : 1;
      const novo = deslocarHex(pos[id_alvo], { q: passo.q * sinal, r: passo.r * sinal }, desl.casas);
      const pHex: Record<IdJogador, { q: number; r: number }> = { ...pos, [id_alvo]: novo };
      partida_pos = { ...partida_pos, posicao_hex: pHex };
      log(partida_pos, logs, {
        tipo: 'status',
        mensagem: `Deslocamento ${desl.tipo} (${desl.casas} casas): ${id_alvo} -> ${novo.q},${novo.r}`,
        autor: id_atacante,
        alvo: id_alvo,
        payload: { deslocamento: desl.tipo, casas: desl.casas, q: novo.q, r: novo.r },
      });
    } else {
      const d0 = partida.distancia ?? 1;
      const d1 = desl.tipo === 'puxar' || desl.tipo === 'recuar'
        ? Math.max(0, d0 - desl.casas)
        : Math.min(12, d0 + desl.casas);
      partida_pos = { ...partida_pos, distancia: d1 };
      log(partida_pos, logs, {
        tipo: 'status',
        mensagem: `Deslocamento ${desl.tipo}: ${d0} -> ${d1}`,
        autor: id_atacante,
        alvo: id_alvo,
        payload: { deslocamento: desl.tipo, casas: desl.casas, distancia: d1 },
      });
    }
  }

  const modDano = typeof efeito.modificador_dano === 'number' ? efeito.modificador_dano : 1;
  const dano = getDanoTecnica(atacante_pos, modDano, getNivelLuta(atacante)) * (spec?.crit_mult ?? 1);
  if (dano > 0) partida_pos = aplicarDanoNoAlvo(partida_pos, id_alvo, dano, logs);

  return {
    ok: true,
    partida: { ...partida_pos, log_combate: [...partida.log_combate, ...logs] },
    logs,
  };
}
// Resolvedor (entry point)
// ============================================================

export function resolverAcao(
  partida: PartidaEstado,
  intencao: IntencaoAcao,
  rng: () => number = Math.random
): ResultadoAcao {
  // Guardas globais
  if (partida.encerrada) {
    return {
      ok: false,
      motivo: 'partida_encerrada',
      partida,
      logs: [],
    };
  }
  if (partida.fase_atual !== 'acao') {
    return {
      ok: false,
      motivo: `fase_errada (${partida.fase_atual} — esperado 'acao')`,
      partida,
      logs: [],
    };
  }

  const id_atacante = partida.jogador_ativo;
  const id_alvo: IdJogador = intencao.alvo_id ?? partida.oponente;

  if (intencao.tipo === 'ataque_basico' && !emAlcance('corpo-a-corpo', partida.distancia ?? 1)) {
    return { ok: false, motivo: `fora_de_alcance (distância=${partida.distancia ?? 1})`, partida, logs: [] };
  }

  switch (intencao.tipo) {
    case 'ataque_basico':
      return acaoAtaqueBasico(partida, id_atacante, id_alvo, intencao, rng);
    case 'arte_marcial':
      return acaoArteMarcial(partida, id_atacante, id_alvo, intencao, rng);
    case 'atirar_prego':
      return acaoAtirarPrego(partida, id_atacante, id_alvo, intencao, rng);
    case 'grampo':
      return acaoGrampo(partida, id_atacante, id_alvo);
    case 'boneco_de_palha':
      return acaoBonecoDePalha(partida, id_atacante, id_alvo, intencao, rng);
    case 'usar_torcer':
      return acaoUsarTorcer(partida, id_atacante, id_alvo);
    case 'usar_barreira':
      return acaoUsarBarreira(partida, id_atacante);
    case 'ativar_pacto':
      return acaoAtivarPacto(partida, id_atacante);
    case 'passar':
      return acaoPassar(partida, id_atacante);
    case 'tecnica':
      return acaoTecnica(partida, id_atacante, id_alvo, intencao);
    case 'esquiva':
    case 'usar_item':
    case 'usar_reacao':
      return {
        ok: false,
        motivo: `tipo_nao_implementado (${intencao.tipo})`,
        partida,
        logs: [],
      };
  }
}

export function aplicarAutomitigacao(alvo: JogadorEstado): boolean {
  return automitigacaoAtiva(alvo.alma_segmentos ?? 4, alvo.ea_atual, alvo.ea_max);
}
