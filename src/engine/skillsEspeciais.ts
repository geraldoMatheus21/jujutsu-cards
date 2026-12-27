/**
 * Skills exclusivas — registro consolidado + dispatcher (task 49d).
 */

import type { Deslocamento } from '../types/game';
import {
  SKILLS_GOJO, specGojo, ehSkillGojo, idsSkillsGojo,
  type SpecSkill, type BonusTaxonomia, type CuraSkill,
} from './skillsEspeciaisGojo';
import {
  SKILLS_NANAMI, specNanami, ehSkillNanami, idsSkillsNanami,
  type SpecSkillNanami,
} from './skillsEspeciaisNanami';
import {
  SKILLS_MEGUMI, SKILLS_NOBARA, specMegumi, specNobara, specMegumiNobara,
  ehSkillMegumi, ehSkillNobara, idsSkillsMegumi, idsSkillsNobara,
  type SpecSkillMegumiNobara,
} from './skillsEspeciaisMegumiNobara';

export {
  SKILLS_GOJO, specGojo, ehSkillGojo, idsSkillsGojo,
  SKILLS_NANAMI, specNanami, ehSkillNanami, idsSkillsNanami,
  SKILLS_MEGUMI, SKILLS_NOBARA, specMegumi, specNobara, specMegumiNobara,
  ehSkillMegumi, ehSkillNobara, idsSkillsMegumi, idsSkillsNobara,
};

export type { SpecSkill, BonusTaxonomia, CuraSkill, SpecSkillNanami, SpecSkillMegumiNobara };

export interface SpecSkillUnificada {
  id: string;
  nome: string;
  deslocamento?: Deslocamento;
  ignora_mitigacao_total?: boolean;
  ignora_barreira?: boolean;
  bonus_taxonomia?: BonusTaxonomia;
  aplica_torcer?: boolean;
  cura?: CuraSkill;
  ignora_defesa_pct?: number;
  critico_garantido?: boolean;
  crit_mult?: number;
  bonus_dano_em_pacto?: { mult: number };
  aplica_barreira_nivel?: 1 | 2 | 3 | 4;
  handler_acao?: string;
}

export type PersonagemSkill = 'gojo' | 'nanami' | 'megumi' | 'nobara';
export type TipoExecucao = 'handler' | 'barreira' | 'efeito';

export interface DispatcherInfo {
  spec: SpecSkillUnificada;
  personagem: PersonagemSkill;
  tipo: TipoExecucao;
}

type EntradaRegistry = { spec: SpecSkillUnificada; personagem: PersonagemSkill };

function buildRegistry(): Record<string, EntradaRegistry> {
  const out: Record<string, EntradaRegistry> = {};
  for (const [id, spec] of Object.entries(SKILLS_GOJO)) {
    out[id] = { spec: spec as SpecSkillUnificada, personagem: 'gojo' };
  }
  for (const [id, spec] of Object.entries(SKILLS_NANAMI)) {
    out[id] = { spec: spec as SpecSkillUnificada, personagem: 'nanami' };
  }
  for (const [id, spec] of Object.entries(SKILLS_MEGUMI)) {
    out[id] = { spec: spec as SpecSkillUnificada, personagem: 'megumi' };
  }
  for (const [id, spec] of Object.entries(SKILLS_NOBARA)) {
    out[id] = { spec: spec as SpecSkillUnificada, personagem: 'nobara' };
  }
  return out;
}

const REGISTRY: Record<string, EntradaRegistry> = buildRegistry();

export function specSkill(id: string): SpecSkillUnificada | null {
  const e = REGISTRY[id];
  return e ? { ...e.spec } : null;
}

export function personagemDeSkill(id: string): PersonagemSkill | null {
  return REGISTRY[id]?.personagem ?? null;
}

export function ehSkillEspecial(id: string): boolean {
  return Object.prototype.hasOwnProperty.call(REGISTRY, id);
}

export function idsSkillsEspeciais(): string[] {
  return Object.keys(REGISTRY).sort();
}

export function idsPorPersonagem(): Record<PersonagemSkill, string[]> {
  const out: Record<PersonagemSkill, string[]> = {
    gojo: [], nanami: [], megumi: [], nobara: [],
  };
  for (const [id, e] of Object.entries(REGISTRY)) {
    out[e.personagem].push(id);
  }
  for (const k of Object.keys(out) as PersonagemSkill[]) {
    out[k].sort();
  }
  return out;
}

export function dispatcherInfo(id: string): DispatcherInfo | null {
  const e = REGISTRY[id];
  if (!e) return null;
  const s = e.spec;
  let tipo: TipoExecucao = 'efeito';
  if (s.handler_acao) {
    tipo = 'handler';
  } else if (s.aplica_barreira_nivel) {
    tipo = 'barreira';
  }
  return { spec: { ...s }, personagem: e.personagem, tipo };
}
