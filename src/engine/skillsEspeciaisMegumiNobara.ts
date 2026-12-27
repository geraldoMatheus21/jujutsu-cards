/**
 * Skills exclusivas — Megumi Fushiguro e Nobara Kugisaki (task 49c).
 */

import type { TipoAcao } from '../types/game';
import type { SpecSkill } from './skillsEspeciaisGojo';

export interface SpecSkillMegumiNobara extends SpecSkill {
  aplica_barreira_nivel?: 1 | 2 | 3 | 4;
  handler_acao?: TipoAcao;
}

export const SKILLS_MEGUMI: Record<string, SpecSkillMegumiNobara> = {
  'cortina-de-ocultacao': {
    id: 'cortina-de-ocultacao',
    nome: 'Cortina de Ocultação',
    aplica_barreira_nivel: 2,
  },
};

export const SKILLS_NOBARA: Record<string, SpecSkillMegumiNobara> = {
  'atirar-prego': {
    id: 'atirar-prego',
    nome: 'Atirar Prego',
    handler_acao: 'atirar_prego',
  },
  grampo: {
    id: 'grampo',
    nome: 'Grampo',
    handler_acao: 'grampo',
  },
  'boneco-de-palha': {
    id: 'boneco-de-palha',
    nome: 'Boneco de Palha',
    handler_acao: 'boneco_de_palha',
  },
};

export function specMegumi(id: string): SpecSkillMegumiNobara | null {
  return SKILLS_MEGUMI[id] ?? null;
}

export function specNobara(id: string): SpecSkillMegumiNobara | null {
  return SKILLS_NOBARA[id] ?? null;
}

export function specMegumiNobara(id: string): SpecSkillMegumiNobara | null {
  return SKILLS_MEGUMI[id] ?? SKILLS_NOBARA[id] ?? null;
}

export function ehSkillMegumi(id: string): boolean {
  return Object.prototype.hasOwnProperty.call(SKILLS_MEGUMI, id);
}

export function ehSkillNobara(id: string): boolean {
  return Object.prototype.hasOwnProperty.call(SKILLS_NOBARA, id);
}

export function idsSkillsMegumi(): string[] {
  return Object.keys(SKILLS_MEGUMI).sort();
}

export function idsSkillsNobara(): string[] {
  return Object.keys(SKILLS_NOBARA).sort();
}
