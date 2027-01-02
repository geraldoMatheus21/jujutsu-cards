/** Dedo do Sukuna — 20 no deck, 1 a cada 10 rounds, possessão 10 rounds (Cadastro). */
export const DEDOS_MAX_PARTIDA = 20;
export const DEDOS_INTERVALO_ROUNDS = 10;
export const POSSEESSAO_ROUNDS = 10;

export interface DedoEstado { consumidos: number; ultimo_round: number; possessao_restante: number }

export function dedoEstadoInicial(): DedoEstado { return { consumidos: 0, ultimo_round: -999, possessao_restante: 0 }; }

export function podeConsumirDedo(e: DedoEstado, round: number): boolean {
  if (e.consumidos >= DEDOS_MAX_PARTIDA) return false;
  return round - e.ultimo_round >= DEDOS_INTERVALO_ROUNDS;
}

export function consumirDedo(e: DedoEstado, round: number): DedoEstado {
  if (!podeConsumirDedo(e, round)) return { ...e, possessao_restante: POSSEESSAO_ROUNDS };
  return { ...e, consumidos: e.consumidos + 1, ultimo_round: round };
}

export function buffDedo(pct = 0.1): number { return 1 + pct; }
