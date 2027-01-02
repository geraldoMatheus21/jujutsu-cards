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

export function nativasDeBarreira(tecnicasBarreira: number): TipoBarreira[] {
  const out: TipoBarreira[] = [];
  if (tecnicasBarreira >= 4) out.push('cortina');
  if (tecnicasBarreira >= 2) out.push('bloqueio_ea');
  if (tecnicasBarreira >= 1) out.push('bloqueio_fisico');
  return out;
}

export interface BarreiraV2 { tipo: TipoBarreira; casca?: CascaDirecional; hp_max: number; hp_atual: number; ativa: boolean; nivel: number }

export function criarBarreiraV2(tipo: TipoBarreira, hpBase: number, nivel: number, casca?: CascaDirecional): BarreiraV2 {
  const hp = hpBase * hpMultBarreira(nivel);
  return { tipo, casca, hp_max: hp, hp_atual: hp, ativa: true, nivel };
}

export function bloqueiaEa(b: BarreiraV2): boolean {
  return b.ativa && (b.tipo === 'bloqueio_ea' || b.tipo === 'bloqueio_fisico' || b.tipo === 'cortina');
}

export function bloqueiaFisico(b: BarreiraV2): boolean {
  return b.ativa && (b.tipo === 'bloqueio_fisico' || b.tipo === 'direcional');
}

export function barreiraEncomendada(tipo: TipoBarreira, hpBase: number, nivel: number): BarreiraV2 {
  return criarBarreiraV2(tipo, hpBase, nivel);
}
