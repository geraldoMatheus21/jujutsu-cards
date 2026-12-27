/**
 * Skills exclusivas — Gojo Satoru (task 49a).
 * Registro DECLARATIVO do comportamento das 6 skills canônicas.
 * Estatísticas (custo_ea, alcance, modificadores) vivem em rules-global.json.
 */

import type { Deslocamento } from '../types/game';

export interface BonusTaxonomia {
  categoria: string;
  mult: number;
}

export interface CuraSkill {
  pv_flat?: number;
  pv_pct?: number;
  remove_torcer?: boolean;
}

export interface SpecSkill {
  id: string;
  nome: string;
  deslocamento?: Deslocamento;
  ignora_mitigacao_total?: boolean;
  ignora_barreira?: boolean;
  bonus_taxonomia?: BonusTaxonomia;
  aplica_torcer?: boolean;
  cura?: CuraSkill;
}

export const SKILLS_GOJO: Record<string, SpecSkill> = {
  azul: {
    id: 'azul',
    nome: 'Azul',
    deslocamento: { tipo: 'empurrar', casas: 6 },
  },
  'azul-super-avanco': {
    id: 'azul-super-avanco',
    nome: 'Azul — Super Avanço',
    ignora_mitigacao_total: true,
  },
  'azul-torcer': {
    id: 'azul-torcer',
    nome: 'Azul — Torcer',
    aplica_torcer: true,
  },
  'reversao-de-feitico': {
    id: 'reversao-de-feitico',
    nome: 'Reversão de Feitiço',
    cura: { remove_torcer: true },
  },
  vermelho: {
    id: 'vermelho',
    nome: 'Vermelho',
    bonus_taxonomia: { categoria: 'espirito-amaldicoado', mult: 1.5 },
  },
  'vazio-roxo': {
    id: 'vazio-roxo',
    nome: 'Vazio Roxo',
    deslocamento: { tipo: 'empurrar', casas: 10 },
  },
};

export function specGojo(id: string): SpecSkill | null {
  return SKILLS_GOJO[id] ?? null;
}

export function ehSkillGojo(id: string): boolean {
  return Object.prototype.hasOwnProperty.call(SKILLS_GOJO, id);
}

export function idsSkillsGojo(): string[] {
  return Object.keys(SKILLS_GOJO).sort();
}
