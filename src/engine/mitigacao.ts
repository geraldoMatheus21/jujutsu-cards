/**
 * Motor de mitigação de dano — Jujutsu Cards.
 *
 * Duas entradas:
 *
 *   1) aplicarMitigacao(input) — versão base (task 8), intacta.
 *      Pipeline: dano_bruto -> LoL com def_atual -> bloqueio % -> escudo absoluto.
 *
 *   2) mitigarComSwitch(input) — versão completa (task 26).
 *      Pipeline: dano_bruto -> switch EA (def_atual dinâmico) -> barreira (absorve)
 *      -> armadura (LoL com def_atual) -> dano final em PV.
 *
 * Fórmula LoL (ambas): dano_final = dano_bruto * (10 / (10 + def_atual))
 */

import rulesGlobal from '../../data/config/rules-global.json';
import type { Barreira } from './barreiraEncomendada';
import { aplicarDano as aplicarDanoNaBarreira } from './barreiraEncomendada';

export type Grau = '3º Grau' | '2º Grau' | '1º Grau' | 'Especial';

export interface MitigacaoInput {
  dano_bruto: number;
  def_base: number;
  grau: Grau;
  switch_on?: boolean;
  /** Fração do dano bloqueada, 0..1 (ex: 0.3 = 30%). */
  bloqueio_pct?: number;
  /** Valor absoluto do escudo de técnica (Mugen etc.). */
  escudo?: number;
}

export interface MitigacaoResult {
  dano_bruto: number;
  def_atual: number;
  multiplicador_switch: number;
  dano_apos_mitigacao: number;
  dano_apos_bloqueio: number;
  dano_final: number;
}

export interface MitigarComSwitchInput {
  dano_bruto: number;
  def_base: number;
  grau: Grau;
  switch_on: boolean;
  /** Barreira opcional — se presente e ativa, absorve dano antes da armadura. */
  barreira?: Barreira | null;
}

export interface MitigarComSwitchResult {
  dano_bruto: number;
  def_atual: number;
  multiplicador_switch: number;
  /** Dano que chega na armadura (após absorção da barreira). */
  dano_apos_barreira: number;
  /** Barreira resultante (nova instância; pode ter quebrado). null se não havia barreira. */
  barreira_resultante: Barreira | null;
  /** Dano final que vai pros PVs. */
  dano_final: number;
  barreira_quebrada: boolean;
}

/** Lê o switch_ea_mult do grau em rules-global.json. */
export function multiplicadorSwitch(grau: Grau): number {
  const graus = (rulesGlobal as any).tabelas?.graus;
  const mult = graus?.[grau]?.switch_ea_mult;
  if (typeof mult !== 'number') {
    throw new Error(`Grau desconhecido ou sem switch_ea_mult: ${grau}`);
  }
  return mult;
}

/** DEF atual — já com o bônus do switch EA quando ligado. */
export function defAtual(def_base: number, grau: Grau, switch_on: boolean): number {
  return switch_on ? def_base * multiplicadorSwitch(grau) : def_base;
}

/** Aplica mitigação base + bloqueio + escudo, na ordem da spec. */
export function aplicarMitigacao(input: MitigacaoInput): MitigacaoResult {
  const {
    dano_bruto,
    def_base,
    grau,
    switch_on = false,
    bloqueio_pct = 0,
    escudo = 0,
  } = input;

  const mult = switch_on ? multiplicadorSwitch(grau) : 1;
  const d_atual = def_base * mult;

  // Fórmula base (estilo LoL)
  const dano_apos_mitigacao = dano_bruto * (10 / (10 + d_atual));

  // Camada 1: bloqueio percentual (clamp 0..1)
  const bloqueio_clamped = Math.max(0, Math.min(1, bloqueio_pct));
  const dano_apos_bloqueio = dano_apos_mitigacao * (1 - bloqueio_clamped);

  // Camada 2: escudo absoluto (Mugen, etc.)
  const dano_final = Math.max(0, dano_apos_bloqueio - Math.max(0, escudo));

  return {
    dano_bruto,
    def_atual: d_atual,
    multiplicador_switch: mult,
    dano_apos_mitigacao,
    dano_apos_bloqueio,
    dano_final,
  };
}

/**
 * Mitigação completa com switch EA defensivo + barreira + armadura (task 26).
 *
 * Pipeline:
 *   1. def_atual = def_base * switch_ea_mult[grau] (se switch ON; senão def_base)
 *   2. Se barreira ativa: barreira absorve (fórmula própria, ver barreiraEncomendada.ts)
 *      → dano_excedente passa; barreira quebrada = true se hp_atual <= 0
 *   3. Armadura (LoL): dano_final = dano_restante * (10 / (10 + def_atual))
 *
 * Se não houver barreira (null/undefined/inativa), passo 2 é no-op.
 */
export function mitigarComSwitch(input: MitigarComSwitchInput): MitigarComSwitchResult {
  const { dano_bruto, def_base, grau, switch_on, barreira = null } = input;

  const mult = switch_on ? multiplicadorSwitch(grau) : 1;
  const d_atual = def_base * mult;

  let dano_restante = dano_bruto;
  let barreira_resultante: Barreira | null = barreira;
  let barreira_quebrada = false;

  if (barreira && barreira.ativa && dano_bruto > 0) {
    const dano_barreira = aplicarDanoNaBarreira(barreira, dano_bruto);
    barreira_resultante = dano_barreira.barreira;
    barreira_quebrada = dano_barreira.quebrada;
    dano_restante = dano_barreira.dano_excedente;
  }

  const dano_final = dano_restante * (10 / (10 + d_atual));

  return {
    dano_bruto,
    def_atual: d_atual,
    multiplicador_switch: mult,
    dano_apos_barreira: dano_restante,
    barreira_resultante,
    dano_final,
    barreira_quebrada,
  };
}

// ============================================================
// Dado de potência por grau (Slot 04)
// ============================================================
export interface DadoPotencia { faces: number; pct_min: number; pct_max: number }

export function dadoPotenciaDoGrau(grau: string): DadoPotencia {
  const g = (rulesGlobal as any)?.dado_potencia?.graus?.[grau];
  if (g && typeof g.faces === 'number') return g as DadoPotencia;
  return { faces: 6, pct_min: 0.6, pct_max: 1.1 };
}

export function rolarDadoPotencia(grau: string, rng: () => number = Math.random): { face: number; faces: number; pct: number } {
  const d = dadoPotenciaDoGrau(grau);
  const face = Math.min(d.faces, Math.max(1, Math.floor(rng() * d.faces) + 1));
  const pct = d.pct_min + ((face - 1) / Math.max(1, d.faces - 1)) * (d.pct_max - d.pct_min);
  return { face, faces: d.faces, pct: Math.round(pct * 100) / 100 };
}

// ============================================================
// Slot 13 — EA > Alma e quebra da automitigação
// ============================================================
export const LIMIAR_ALMA_BAIXA_SEGMENTOS = 2;
export const LIMIAR_EA_CRITICO_PCT = 0.2;

export function automitigacaoAtiva(alma_segmentos: number, ea_atual: number, ea_max: number): boolean {
  if (alma_segmentos <= LIMIAR_ALMA_BAIXA_SEGMENTOS && ea_max > 0 && ea_atual / ea_max <= LIMIAR_EA_CRITICO_PCT) return false;
  return true;
}

export function absorverComEa(dano_bruto: number, ea_atual: number): { dano_restante: number; ea_restante: number; absorvido: number } {
  const absorvido = Math.max(0, Math.min(ea_atual, dano_bruto));
  return { dano_restante: Math.max(0, dano_bruto - absorvido), ea_restante: ea_atual - absorvido, absorvido };
}

// ============================================================
// Slot 11 — Esquiva
// ============================================================
export function aplicarEsquiva(dano_bruto: number, chance_esquiva: number, rng: () => number = Math.random): { dano: number; esquivou: boolean } {
  const c = Math.max(0, Math.min(0.95, chance_esquiva));
  const esquivou = rng() < c;
  return { dano: esquivou ? 0 : dano_bruto, esquivou };
}
