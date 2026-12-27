/**
 * Motor de reações fora do turno — Jujutsu Cards (task 47).
 *
 * Reações são cartas ativadas pelo defensor durante o turno do oponente,
 * em resposta a gatilhos específicos:
 *   - ao_receber_ataque_corpo_a_corpo
 *   - ao_sofrer_tecnica_ea
 *   - ao_quebrar_barreira
 *
 * Fluxo (chamado por acao.ts na task 50, ANTES de mitigarComSwitch):
 *   1. listarReacoesValidas() → candidatas na mão do defensor com EA suficiente
 *   2. aplicarReacao() → modifica dano_bruto + contra_dano (se houver)
 *   3. acao.ts aplica o dano_bruto modificado em mitigarComSwitch
 *   4. acao.ts aplica contra_dano no atacante, se > 0
 *
 * Módulo puro: recebe tudo por parâmetro, retorna resultado novo.
 */

export type GatilhoReacao =
  | 'ao_receber_ataque_corpo_a_corpo'
  | 'ao_sofrer_tecnica_ea'
  | 'ao_quebrar_barreira';

export const GATILHOS: readonly GatilhoReacao[] = [
  'ao_receber_ataque_corpo_a_corpo',
  'ao_sofrer_tecnica_ea',
  'ao_quebrar_barreira',
];

export type EfeitoReacao = 'esquiva' | 'reducao' | 'contra-golpe';

export const EFEITOS: readonly EfeitoReacao[] = [
  'esquiva',
  'reducao',
  'contra-golpe',
];

export interface CartaReacao {
  id: string;
  nome: string;
  gatilhos: GatilhoReacao[];
  custo_ea: number;
  efeito: EfeitoReacao;
  reducao_pct?: number;
  reducao_fixa?: number;
  contra_dano?: number;
  deixa_passar_dano?: boolean;
}

export interface ContextoReacao {
  gatilho: GatilhoReacao;
  dano_bruto: number;
  ea_defensor: number;
  ea_mult_defensor: number;
}

export interface CartaReacaoResolvida {
  carta: CartaReacao;
  custo_efetivo: number;
  pode_usar: boolean;
  motivo?: string;
}

export interface ResultadoReacao {
  dano_bruto_apos: number;
  contra_dano: number;
  custo_ea_gasto: number;
  resumo: string;
}

export function gatilhoValido(g: string): g is GatilhoReacao {
  return (GATILHOS as readonly string[]).includes(g);
}

export function efeitoValido(e: string): e is EfeitoReacao {
  return (EFEITOS as readonly string[]).includes(e);
}

export function normalizarCartaReacao(raw: unknown): CartaReacao | null {
  if (!raw || typeof raw !== 'object') return null;
  const r = raw as Record<string, unknown>;
  const id = typeof r.id === 'string' && r.id ? r.id : null;
  if (!id) return null;
  const nome = typeof r.nome === 'string' && r.nome ? r.nome : id;
  const gatilhos_raw = r.gatilhos;
  if (!Array.isArray(gatilhos_raw)) return null;
  const gatilhos: GatilhoReacao[] = [];
  for (const g of gatilhos_raw) {
    if (typeof g === 'string' && gatilhoValido(g)) gatilhos.push(g);
  }
  if (gatilhos.length === 0) return null;
  const efeito_raw = r.efeito;
  if (typeof efeito_raw !== 'string' || !efeitoValido(efeito_raw)) return null;
  const custo_ea = typeof r.custo_ea === 'number' ? r.custo_ea : 0;
  return {
    id, nome, gatilhos, custo_ea, efeito: efeito_raw,
    reducao_pct: typeof r.reducao_pct === 'number' ? r.reducao_pct : undefined,
    reducao_fixa: typeof r.reducao_fixa === 'number' ? r.reducao_fixa : undefined,
    contra_dano: typeof r.contra_dano === 'number' ? r.contra_dano : undefined,
    deixa_passar_dano:
      typeof r.deixa_passar_dano === 'boolean' ? r.deixa_passar_dano : undefined,
  };
}

export function cartaReageAo(carta: CartaReacao, gatilho: GatilhoReacao): boolean {
  return carta.gatilhos.includes(gatilho);
}

export function custoEfetivo(carta: CartaReacao, ea_mult: number): number {
  return Math.max(0, carta.custo_ea * ea_mult);
}

export function podeUsar(
  carta: CartaReacao,
  ctx: ContextoReacao
): { ok: boolean; motivo?: string; custo_efetivo: number } {
  const custo = custoEfetivo(carta, ctx.ea_mult_defensor);
  if (!cartaReageAo(carta, ctx.gatilho)) {
    return { ok: false, motivo: 'gatilho_nao_compativel', custo_efetivo: custo };
  }
  if (ctx.ea_defensor < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)}, atual=${ctx.ea_defensor.toFixed(2)})`,
      custo_efetivo: custo,
    };
  }
  return { ok: true, custo_efetivo: custo };
}

export function listarReacoesValidas(
  cartas: CartaReacao[],
  ctx: ContextoReacao
): CartaReacaoResolvida[] {
  const out: CartaReacaoResolvida[] = [];
  for (const c of cartas) {
    const check = podeUsar(c, ctx);
    out.push({
      carta: c,
      custo_efetivo: check.custo_efetivo,
      pode_usar: check.ok,
      motivo: check.motivo,
    });
  }
  return out;
}

export function reacoesAtivaveis(
  cartas: CartaReacao[],
  ctx: ContextoReacao
): CartaReacao[] {
  return cartas.filter((c) => podeUsar(c, ctx).ok);
}

export function aplicarReacao(
  carta: CartaReacao,
  ctx: ContextoReacao
): ResultadoReacao {
  const custo = custoEfetivo(carta, ctx.ea_mult_defensor);
  const bruto = Math.max(0, ctx.dano_bruto);
  let dano_apos = bruto;
  let contra = 0;
  let resumo = `Reação "${carta.nome}" (${carta.efeito})`;

  switch (carta.efeito) {
    case 'esquiva': {
      dano_apos = 0;
      resumo = `${carta.nome}: ESQUIVA — dano do ataque zerado`;
      break;
    }
    case 'reducao': {
      const pct = Math.max(0, Math.min(1, carta.reducao_pct ?? 0));
      const fixa = Math.max(0, carta.reducao_fixa ?? 0);
      const reduzido = bruto * (1 - pct) - fixa;
      dano_apos = Math.max(0, reduzido);
      resumo = `${carta.nome}: REDUÇÃO ${(pct * 100).toFixed(0)}%${
        fixa > 0 ? ` - ${fixa.toFixed(2)}` : ''
      } (bruto ${bruto.toFixed(2)} → ${dano_apos.toFixed(2)})`;
      break;
    }
    case 'contra-golpe': {
      contra = Math.max(0, carta.contra_dano ?? 0);
      if (carta.deixa_passar_dano === false) {
        dano_apos = 0;
      }
      resumo = `${carta.nome}: CONTRA-GOLPE ${contra.toFixed(2)} (dano do ataque: ${dano_apos.toFixed(2)})`;
      break;
    }
  }

  return {
    dano_bruto_apos: dano_apos,
    contra_dano: contra,
    custo_ea_gasto: custo,
    resumo,
  };
}

export function aplicarPrimeiraValida(
  cartas: CartaReacao[],
  ctx: ContextoReacao
): { carta: CartaReacao; resultado: ResultadoReacao } | null {
  for (const c of cartas) {
    if (podeUsar(c, ctx).ok) {
      return { carta: c, resultado: aplicarReacao(c, ctx) };
    }
  }
  return null;
}
