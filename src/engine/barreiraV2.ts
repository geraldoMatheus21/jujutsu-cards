/**
 * Barreiras v2 — 4 tipos + escala de HP por nível (Cadastro de Feiticeiros).
 */
export type TipoBarreira = 'cortina' | 'bloqueio_ea' | 'bloqueio_fisico' | 'direcional';
export type CascaDirecional = 'prender' | 'proteger';

export const ESCALA_HP_BARREIRA: Record<number, number> = { 1: 1, 2: 1.5, 3: 2, 4: 2.5, 5: 3, 6: 5 };

export function hpMultBarreira(nivel: number): number {
  const n = Math.max(1, Math.min(6, Math.floor(nivel)));
  return ESCALA_HP_BARREIRA[n] ?? 1;
}
