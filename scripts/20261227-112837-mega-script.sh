#!/usr/bin/env bash
# tatico-mega.sh — cria os 20 arquivos da fila 47-59 + commit final
set -euo pipefail

echo "==> tatico-mega: 20 arquivos + commit"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

write_file() {
  local rel="$1"
  local FILE="$RAIZ/$rel"
  local TMP
  TMP="$(mktemp)"
  cat > "$TMP"
  if [ -e "$FILE" ]; then
    if cmp -s "$TMP" "$FILE"; then
      echo "SKIP: $rel"
      rm -f "$TMP"
      return 0
    fi
    echo "ERRO: $rel diverge" >&2
    diff -u "$FILE" "$TMP" >&2 || true
    rm -f "$TMP"
    return 1
  fi
  mkdir -p "$(dirname "$FILE")"
  cp "$TMP" "$FILE"
  rm -f "$TMP"
  echo "OK: $rel"
}

write_file "src/engine/reacao.ts" <<'EOF'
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
EOF

write_file "src/engine/condicao.ts" <<'EOF'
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
EOF

write_file "src/engine/skillsEspeciaisGojo.ts" <<'EOF'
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
EOF

write_file "src/engine/skillsEspeciaisNanami.ts" <<'EOF'
/**
 * Skills exclusivas — Kento Nanami (task 49b).
 */

import type { SpecSkill } from './skillsEspeciaisGojo';

export interface SpecSkillNanami extends SpecSkill {
  ignora_defesa_pct?: number;
  critico_garantido?: boolean;
  crit_mult?: number;
  bonus_dano_em_pacto?: { mult: number };
}

export const SKILLS_NANAMI: Record<string, SpecSkillNanami> = {
  'proporcao-7-3': {
    id: 'proporcao-7-3',
    nome: 'Proporção 7:3',
    ignora_defesa_pct: 0.7,
    critico_garantido: true,
    crit_mult: 1.5,
  },
  'hora-extra': {
    id: 'hora-extra',
    nome: 'Hora Extra (Restrição)',
    bonus_dano_em_pacto: { mult: 1.5 },
  },
};

export function specNanami(id: string): SpecSkillNanami | null {
  return SKILLS_NANAMI[id] ?? null;
}

export function ehSkillNanami(id: string): boolean {
  return Object.prototype.hasOwnProperty.call(SKILLS_NANAMI, id);
}

export function idsSkillsNanami(): string[] {
  return Object.keys(SKILLS_NANAMI).sort();
}
EOF

write_file "src/engine/skillsEspeciaisMegumiNobara.ts" <<'EOF'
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
EOF

write_file "src/engine/skillsEspeciais.ts" <<'EOF'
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
EOF

write_file "src/engine/integradorTatico.ts" <<'EOF'
/**
 * Integrador tático — Jujutsu Cards (task 50a).
 * Camada de composição que amarra shikigami, condicao, reacao, skillsEspeciais.
 * Reação + flags de dano ficam pra 50b (precisa patch em acao.ts).
 */

import type {
  PartidaEstado, JogadorEstado, LogEntry, IntencaoAcao, ResultadoAcao,
} from '../types/game';

import {
  estadoShikigamiVazio, decrementarTravas as shikigamiDecrementarTravas,
  manutencaoTurno as shikigamiManutencao, invocar as shikigamiInvocar,
  type ShikigamiEstado, type ShikigamiSeed,
} from './shikigami';

import {
  estadoCondicaoVazio, aplicarInicioTurno as condicaoInicio,
  aplicarFimTurno as condicaoFim,
  type CondicaoEstado, type ContextoCondicao,
} from './condicao';

import { dispatcherInfo } from './skillsEspeciais';
import { empurrar, puxar, avancar, recuar } from './posicionamento';

export interface PartidaTatica extends PartidaEstado {
  shikigami?: ShikigamiEstado;
  condicao?: CondicaoEstado;
}

export interface IntegradorDeps {
  resolverAcao: (
    partida: PartidaEstado,
    intencao: IntencaoAcao,
    rng?: () => number
  ) => ResultadoAcao;
}

export interface ResultadoInicioTatico { partida: PartidaTatica; logs: LogEntry[]; }
export interface ResultadoAcaoTatico { partida: PartidaTatica; logs: LogEntry[]; resultado_acao: ResultadoAcao; }
export interface ResultadoFimTatico { partida: PartidaTatica; logs: LogEntry[]; }
export interface ResultadoTurnoTatico { partida: PartidaTatica; logs: LogEntry[]; resultado_acao?: ResultadoAcao; }

export function criarPartidaTatica(partida: PartidaEstado): PartidaTatica {
  return {
    ...partida,
    shikigami: estadoShikigamiVazio(),
    condicao: estadoCondicaoVazio(),
  };
}

function contextoCondicaoDe(partida: PartidaEstado): ContextoCondicao {
  return {
    partida_encerrada: partida.encerrada,
    pv_jogadores: {
      p1: partida.jogadores.p1.pv_atual,
      p2: partida.jogadores.p2.pv_atual,
    },
    ea_jogadores: {
      p1: partida.jogadores.p1.ea_atual,
      p2: partida.jogadores.p2.ea_atual,
    },
    tem_barreira: {
      p1: partida.jogadores.p1.barreira !== null,
      p2: partida.jogadores.p2.barreira !== null,
    },
  };
}

export function executarInicioTurnoTatico(
  partida: PartidaTatica,
  seedsById: Record<string, ShikigamiSeed> = {}
): ResultadoInicioTatico {
  const logs: LogEntry[] = [];
  const ativo_id = partida.jogador_ativo;

  const cond_atual = partida.condicao ?? estadoCondicaoVazio();
  const ctx_cond = contextoCondicaoDe(partida);
  const res_cond = condicaoInicio(cond_atual, ctx_cond);
  for (const r of res_cond.removidas) {
    logs.push({
      turno: partida.turno_atual, fase: 'inicio', tipo: 'status',
      mensagem: `Condição quebrada: ${r.nome}`,
    });
  }

  const shik_atual = partida.shikigami ?? estadoShikigamiVazio();
  const shik_sem_trava = shikigamiDecrementarTravas(shik_atual);
  const ativo = partida.jogadores[ativo_id];
  const res_manut = shikigamiManutencao(ativo, shik_sem_trava, seedsById);

  let partida_pos: PartidaTatica = {
    ...partida, condicao: res_cond.estado, shikigami: res_manut.estado,
  };

  if (res_manut.ea_gasto > 0 || res_manut.destruidos.length > 0) {
    const ativo_pos: JogadorEstado = {
      ...ativo, ea_atual: res_manut.ea_invocador_depois,
    };
    partida_pos = {
      ...partida_pos,
      jogadores: { ...partida_pos.jogadores, [ativo_id]: ativo_pos },
    };
    logs.push({
      turno: partida.turno_atual, fase: 'inicio', tipo: 'ea_gasto',
      mensagem: `Manutenção Shikigami: -${res_manut.ea_gasto.toFixed(2)} EA`,
      autor: ativo_id,
      payload: { ea_gasto: res_manut.ea_gasto, destruidos: res_manut.destruidos.length },
    });
    for (const d of res_manut.destruidos) {
      logs.push({
        turno: partida.turno_atual, fase: 'inicio', tipo: 'status',
        mensagem: `Shikigami ${d.nome} destruído por falta de EA`,
        autor: ativo_id,
      });
    }
  }
  return { partida: partida_pos, logs };
}

export function executarFimTurnoTatico(partida: PartidaTatica): ResultadoFimTatico {
  const logs: LogEntry[] = [];
  const cond_atual = partida.condicao ?? estadoCondicaoVazio();
  const res = condicaoFim(cond_atual);
  for (const e of res.expiradas) {
    logs.push({
      turno: partida.turno_atual, fase: 'resolucao', tipo: 'status',
      mensagem: `Condição expirada: ${e.nome}`,
    });
  }
  return { partida: { ...partida, condicao: res.estado }, logs };
}

function tentarInvocarShikigami(
  partida: PartidaTatica,
  intencao: IntencaoAcao,
  seedsById: Record<string, ShikigamiSeed>
): ResultadoAcao | null {
  if (intencao.tipo !== 'tecnica') return null;
  const seed_id_raw = intencao.parametros?.shikigami_id;
  if (typeof seed_id_raw !== 'string' || !seed_id_raw) return null;

  const seed = seedsById[seed_id_raw];
  if (!seed) {
    return {
      ok: false, motivo: `shikigami_seed_nao_encontrado (${seed_id_raw})`,
      partida, logs: [],
    };
  }

  const ativo_id = partida.jogador_ativo;
  const ativo = partida.jogadores[ativo_id];
  const shik_est = partida.shikigami ?? estadoShikigamiVazio();
  const res = shikigamiInvocar(ativo, shik_est, seed);

  if (!res.ok || !res.token || res.ea_invocador_depois === undefined) {
    return {
      ok: false, motivo: res.motivo ?? 'shikigami_invocacao_falhou',
      partida, logs: [],
    };
  }

  const ativo_pos: JogadorEstado = { ...ativo, ea_atual: res.ea_invocador_depois };
  const partida_pos: PartidaTatica = {
    ...partida,
    jogadores: { ...partida.jogadores, [ativo_id]: ativo_pos },
    shikigami: res.estado,
  };

  const log_entry: LogEntry = {
    turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'acao',
    mensagem: `${ativo.ficha.name} invoca ${res.token.nome} (custo ${seed.custo_invocacao_ea} EA)`,
    autor: ativo_id,
    payload: {
      seed_id: seed.id, custo_ea: seed.custo_invocacao_ea,
      ea_restante: res.ea_invocador_depois,
    },
  };

  return {
    ok: true,
    partida: {
      ...partida_pos,
      log_combate: [...partida_pos.log_combate, log_entry],
    },
    logs: [log_entry],
  };
}

function aplicarDeslocamentoSkill(
  partida: PartidaTatica,
  intencao: IntencaoAcao
): { partida: PartidaTatica; logs: LogEntry[] } {
  if (!intencao.carta_id) return { partida, logs: [] };
  const info = dispatcherInfo(intencao.carta_id);
  if (!info) return { partida, logs: [] };
  const spec = info.spec;
  if (!spec.deslocamento) return { partida, logs: [] };

  const dist_atual = partida.distancia ?? 1;
  const tipo_override = intencao.parametros?.deslocamento_tipo;
  const tipo =
    typeof tipo_override === 'string' ? tipo_override : spec.deslocamento.tipo;
  const casas = spec.deslocamento.casas;

  let nova = dist_atual;
  switch (tipo) {
    case 'empurrar': nova = empurrar(dist_atual, casas); break;
    case 'puxar': nova = puxar(dist_atual, casas); break;
    case 'avancar': nova = avancar(dist_atual, casas); break;
    case 'recuar': nova = recuar(dist_atual, casas); break;
    default: return { partida, logs: [] };
  }
  if (nova === dist_atual) return { partida, logs: [] };

  const entry: LogEntry = {
    turno: partida.turno_atual, fase: partida.fase_atual, tipo: 'acao',
    mensagem: `${spec.nome}: deslocamento ${tipo} ${casas} casas (${dist_atual} → ${nova})`,
    autor: partida.jogador_ativo,
    payload: { tipo, casas, dist_antes: dist_atual, dist_depois: nova },
  };

  return {
    partida: {
      ...partida, distancia: nova,
      log_combate: [...partida.log_combate, entry],
    },
    logs: [entry],
  };
}

export function executarAcaoTatico(
  deps: IntegradorDeps,
  partida: PartidaTatica,
  intencao: IntencaoAcao,
  seedsById: Record<string, ShikigamiSeed> = {},
  rng: () => number = Math.random
): ResultadoAcaoTatico {
  const logs: LogEntry[] = [];
  let resultado_acao: ResultadoAcao;

  const invocacao = tentarInvocarShikigami(partida, intencao, seedsById);
  if (invocacao) {
    resultado_acao = invocacao;
  } else {
    resultado_acao = deps.resolverAcao(partida, intencao, rng);
  }

  let partida_pos: PartidaTatica = {
    ...partida,
    ...(resultado_acao.partida as PartidaTatica),
  };
  logs.push(...resultado_acao.logs);

  if (resultado_acao.ok) {
    const desl = aplicarDeslocamentoSkill(partida_pos, intencao);
    partida_pos = desl.partida;
    logs.push(...desl.logs);
  }

  return { partida: partida_pos, logs, resultado_acao };
}

export function executarTurnoTatico(
  deps: IntegradorDeps,
  partida: PartidaTatica,
  intencao: IntencaoAcao | null,
  seedsById: Record<string, ShikigamiSeed> = {},
  rng: () => number = Math.random
): ResultadoTurnoTatico {
  const logs: LogEntry[] = [];
  const inicio_res = executarInicioTurnoTatico(partida, seedsById);
  let partida_pos = inicio_res.partida;
  logs.push(...inicio_res.logs);

  if (partida_pos.encerrada) return { partida: partida_pos, logs };

  let resultado_acao: ResultadoAcao | undefined;
  if (intencao) {
    const acao_res = executarAcaoTatico(deps, partida_pos, intencao, seedsById, rng);
    partida_pos = acao_res.partida;
    logs.push(...acao_res.logs);
    resultado_acao = acao_res.resultado_acao;
    if (partida_pos.encerrada) return { partida: partida_pos, logs, resultado_acao };
  }

  const fim_res = executarFimTurnoTatico(partida_pos);
  partida_pos = fim_res.partida;
  logs.push(...fim_res.logs);

  return { partida: partida_pos, logs, resultado_acao };
}
EOF

write_file "src/components/ReguaDistancia.tsx" <<'EOF'
/**
 * Régua visual de distância — Jujutsu Cards (task 51).
 */

import React from 'react';

export const ARENA_MIN = 0;
export const ARENA_MAX = 12;

export type Alcance = 'corpo-a-corpo' | 'curta' | 'media' | 'longa' | 'casas';

const FAIXAS: Record<Exclude<Alcance, 'casas'>, [number, number]> = {
  'corpo-a-corpo': [0, 1],
  curta: [1, 2],
  media: [3, 5],
  longa: [6, 12],
};

function faixaDoAlcance(alcance: Alcance | undefined, casas_exatas: number | undefined): [number, number] | null {
  if (!alcance) return null;
  if (alcance === 'casas') {
    if (typeof casas_exatas !== 'number') return null;
    return [casas_exatas, casas_exatas];
  }
  return FAIXAS[alcance];
}

export interface ReguaDistanciaProps {
  distancia: number;
  alcance?: Alcance;
  casas_exatas?: number;
  onAvancar?: () => void;
  onRecuar?: () => void;
  disabled?: boolean;
  label_atacante?: string;
  label_alvo?: string;
}

export function ReguaDistancia({
  distancia, alcance, casas_exatas, onAvancar, onRecuar,
  disabled = false, label_atacante = 'Você', label_alvo = 'Oponente',
}: ReguaDistanciaProps): React.ReactElement {
  const dist = Math.max(ARENA_MIN, Math.min(ARENA_MAX, Math.round(distancia)));
  const faixa = faixaDoAlcance(alcance, casas_exatas);
  const em_alcance = faixa !== null && dist >= faixa[0] && dist <= faixa[1];

  const casas: number[] = [];
  for (let i = ARENA_MIN; i <= ARENA_MAX; i++) casas.push(i);

  const button_style: React.CSSProperties = {
    padding: '4px 10px', border: '1px solid #888', borderRadius: 4,
    background: disabled ? '#ccc' : '#f5f5f5',
    cursor: disabled ? 'not-allowed' : 'pointer',
    fontSize: 12, opacity: disabled ? 0.5 : 1,
  };

  return (
    <div className="regua-distancia" style={{
      padding: 8, border: '1px solid #555', borderRadius: 6,
      background: '#1a1a1a', color: '#eee', fontFamily: 'monospace',
    }}>
      <div style={{
        display: 'flex', justifyContent: 'space-between',
        marginBottom: 6, fontSize: 12, alignItems: 'center',
      }}>
        <span>{label_atacante} ↔ {label_alvo}</span>
        <span style={{
          padding: '2px 8px', borderRadius: 4,
          background: em_alcance ? '#1e88e5' : '#555',
          color: '#fff', fontWeight: 'bold',
        }}>
          {dist} casa{dist !== 1 ? 's' : ''}
          {alcance ? ` (${alcance}${em_alcance ? ' ✓' : ''})` : ''}
        </span>
      </div>

      <div style={{
        position: 'relative', height: 28,
        background: '#333', borderRadius: 4, marginBottom: 6,
      }}>
        {faixa && (
          <div style={{
            position: 'absolute', top: 0, bottom: 0,
            left: `${(faixa[0] / ARENA_MAX) * 100}%`,
            width: `${((faixa[1] - faixa[0]) / ARENA_MAX) * 100}%`,
            background: em_alcance ? 'rgba(30,136,229,0.45)' : 'rgba(30,136,229,0.20)',
            borderRadius: 4,
          }} />
        )}
        <div style={{
          position: 'absolute',
          left: `${(dist / ARENA_MAX) * 100}%`,
          top: '50%', transform: 'translate(-50%, -50%)',
          width: 16, height: 16, borderRadius: '50%',
          background: em_alcance ? '#4fc3f7' : '#ffb300',
          border: '2px solid #fff', boxShadow: '0 0 4px rgba(0,0,0,0.7)',
        }} title={`distância atual = ${dist}`} />
      </div>

      <div style={{
        display: 'flex', justifyContent: 'space-between',
        fontSize: 9, color: '#999', marginBottom: 6,
      }}>
        {casas.map((c) => (
          <span key={c} style={{ width: '100%', textAlign: 'center' }}>{c}</span>
        ))}
      </div>

      <div style={{ display: 'flex', gap: 6, justifyContent: 'center' }}>
        <button type="button" onClick={onAvancar}
          disabled={disabled || dist <= ARENA_MIN} style={button_style}>
          ← Avançar
        </button>
        <button type="button" onClick={onRecuar}
          disabled={disabled || dist >= ARENA_MAX} style={button_style}>
          Recuar →
        </button>
      </div>
    </div>
  );
}

export default ReguaDistancia;
EOF

echo "==> parte 1/2 concluída (8 arquivos)"