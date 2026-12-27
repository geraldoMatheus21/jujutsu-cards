/**
 * Motor de cartas de condição e eventos globais — Jujutsu Cards (task 48).
 *
 * Cartas de condição alteram o estado global do campo por um período
 * (`duracao_rodadas`) e podem encerrar antes se uma `condicao_quebra` for
 * cumprida. `duracao_rodadas = 0` significa INDEFINIDA (só expira por quebra).
 *
 * Módulo puro: recebe estado e contexto, retorna estado novo.
 */

import type { IdJogador } from '../types/game';

export type TipoQuebra =
  | 'pv_alvo_zerado'
  | 'barreira_zerada'
  | 'ea_conjurador_zerada'
  | 'partida_encerrada'
  | 'nunca';

export const TIPOS_QUEBRA: readonly TipoQuebra[] = [
  'pv_alvo_zerado',
  'barreira_zerada',
  'ea_conjurador_zerada',
  'partida_encerrada',
  'nunca',
];

export interface CondicaoQuebra {
  tipo: TipoQuebra;
  alvo_id?: IdJogador;
}

export interface CartaCondicao {
  id: string;
  nome: string;
  descricao?: string;
  duracao_rodadas: number;
  modificadores_globais: Record<string, number>;
  condicao_quebra?: CondicaoQuebra;
}

export interface CondicaoAtiva {
  id: string;
  nome: string;
  conjurador: IdJogador;
  duracao_restante: number;
  modificadores_globais: Record<string, number>;
  condicao_quebra?: CondicaoQuebra;
}

export interface CondicaoEstado {
  ativas: CondicaoAtiva[];
}

export interface ContextoCondicao {
  partida_encerrada: boolean;
  pv_jogadores: Record<IdJogador, number>;
  ea_jogadores: Record<IdJogador, number>;
  tem_barreira: Record<IdJogador, boolean>;
}

export interface ResultadoAtivacao {
  ok: boolean;
  motivo?: string;
  estado: CondicaoEstado;
  condicao?: CondicaoAtiva;
}

export interface ResultadoInicioTurno {
  estado: CondicaoEstado;
  removidas: CondicaoAtiva[];
}

export interface ResultadoFimTurno {
  estado: CondicaoEstado;
  expiradas: CondicaoAtiva[];
}

export function estadoCondicaoVazio(): CondicaoEstado {
  return { ativas: [] };
}

export function tipoQuebraValido(t: string): t is TipoQuebra {
  return (TIPOS_QUEBRA as readonly string[]).includes(t);
}

export function normalizarCartaCondicao(raw: unknown): CartaCondicao | null {
  if (!raw || typeof raw !== 'object') return null;
  const r = raw as Record<string, unknown>;
  const id = typeof r.id === 'string' && r.id ? r.id : null;
  if (!id) return null;
  const nome = typeof r.nome === 'string' && r.nome ? r.nome : id;
  const duracao = typeof r.duracao_rodadas === 'number' ? r.duracao_rodadas : NaN;
  if (!Number.isFinite(duracao) || duracao < 0) return null;
  const mods_raw = r.modificadores_globais;
  const modificadores_globais: Record<string, number> = {};
  if (mods_raw && typeof mods_raw === 'object') {
    for (const [k, v] of Object.entries(mods_raw as Record<string, unknown>)) {
      if (typeof v === 'number' && Number.isFinite(v)) {
        modificadores_globais[k] = v;
      } else if (typeof v === 'boolean') {
        modificadores_globais[k] = v ? 1 : 0;
      }
    }
  }
  let condicao_quebra: CondicaoQuebra | undefined;
  if (r.condicao_quebra && typeof r.condicao_quebra === 'object') {
    const q = r.condicao_quebra as Record<string, unknown>;
    const tipo = typeof q.tipo === 'string' ? q.tipo : '';
    if (tipoQuebraValido(tipo)) {
      condicao_quebra = { tipo };
      if (q.alvo_id === 'p1' || q.alvo_id === 'p2') {
        condicao_quebra.alvo_id = q.alvo_id;
      }
    }
  }
  return {
    id,
    nome,
    descricao: typeof r.descricao === 'string' ? r.descricao : undefined,
    duracao_rodadas: duracao,
    modificadores_globais,
    condicao_quebra,
  };
}

export function podeAtivar(
  estado: CondicaoEstado,
  carta: CartaCondicao
): { ok: boolean; motivo?: string } {
  if (!Number.isFinite(carta.duracao_rodadas) || carta.duracao_rodadas < 0) {
    return { ok: false, motivo: 'duracao_invalida' };
  }
  if (estado.ativas.some((c) => c.id === carta.id)) {
    return { ok: false, motivo: 'ja_ativa' };
  }
  return { ok: true };
}

export function ativar(
  estado: CondicaoEstado,
  carta: CartaCondicao,
  conjurador: IdJogador
): ResultadoAtivacao {
  const check = podeAtivar(estado, carta);
  if (!check.ok) {
    return { ok: false, motivo: check.motivo, estado };
  }
  const cond: CondicaoAtiva = {
    id: carta.id,
    nome: carta.nome,
    conjurador,
    duracao_restante: carta.duracao_rodadas,
    modificadores_globais: { ...carta.modificadores_globais },
    condicao_quebra: carta.condicao_quebra
      ? { ...carta.condicao_quebra }
      : undefined,
  };
  return {
    ok: true,
    estado: { ativas: [...estado.ativas, cond] },
    condicao: cond,
  };
}

export function verificarQuebra(cond: CondicaoAtiva, ctx: ContextoCondicao): boolean {
  const q = cond.condicao_quebra;
  if (!q) return false;
  switch (q.tipo) {
    case 'partida_encerrada':
      return ctx.partida_encerrada;
    case 'pv_alvo_zerado': {
      const alvo = q.alvo_id;
      if (!alvo) return false;
      return (ctx.pv_jogadores[alvo] ?? 1) <= 0;
    }
    case 'barreira_zerada': {
      const alvo = q.alvo_id;
      if (!alvo) return false;
      return ctx.tem_barreira[alvo] === false;
    }
    case 'ea_conjurador_zerada': {
      return (ctx.ea_jogadores[cond.conjurador] ?? 1) <= 0;
    }
    case 'nunca':
    default:
      return false;
  }
}

export function aplicarInicioTurno(
  estado: CondicaoEstado,
  ctx: ContextoCondicao
): ResultadoInicioTurno {
  const removidas: CondicaoAtiva[] = [];
  const ativas: CondicaoAtiva[] = [];
  for (const c of estado.ativas) {
    if (verificarQuebra(c, ctx)) removidas.push(c);
    else ativas.push(c);
  }
  return { estado: { ativas }, removidas };
}

export function aplicarFimTurno(estado: CondicaoEstado): ResultadoFimTurno {
  const expiradas: CondicaoAtiva[] = [];
  const ativas: CondicaoAtiva[] = [];
  for (const c of estado.ativas) {
    if (c.duracao_restante === 0) {
      ativas.push(c);
      continue;
    }
    const nova = c.duracao_restante - 1;
    if (nova <= 0) {
      expiradas.push({ ...c, duracao_restante: 0 });
    } else {
      ativas.push({ ...c, duracao_restante: nova });
    }
  }
  return { estado: { ativas }, expiradas };
}

export function modificadoresAgregados(estado: CondicaoEstado): Record<string, number> {
  const out: Record<string, number> = {};
  for (const c of estado.ativas) {
    for (const [k, v] of Object.entries(c.modificadores_globais)) {
      out[k] = (out[k] ?? 0) + v;
    }
  }
  return out;
}

export function condicoesAtivas(estado: CondicaoEstado): CondicaoAtiva[] {
  return estado.ativas.map((c) => ({
    ...c,
    modificadores_globais: { ...c.modificadores_globais },
    condicao_quebra: c.condicao_quebra ? { ...c.condicao_quebra } : undefined,
  }));
}
