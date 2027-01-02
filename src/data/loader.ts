/**
 * Camada de carregamento estático tipado — Jujutsu Cards (task 37).
 *
 * Carrega os JSONs do projeto via imports estáticos do Vite (sem fetch,
 * sem import() dinâmico) e expõe getters com validação básica de integridade.
 *
 * Arquivos carregados:
 *   - data/config/rules-global.json
 *   - data/decks/morte-do-feto-seed.json
 *   - data/decks/shikigamis-seed.json
 *   - data/characters/01..05-*.json (5 fichas)
 *
 * Validação lazy + cache:
 *   - getFicha(id) / getTodasFichas() validam na 1ª chamada, cacheiam
 *   - Falhas lançam Error com contexto (arquivo + campo)
 *
 * Caminho: src/data/loader.ts → ../../data/ (assumindo data/ na raiz).
 * Se mover data/ pra dentro de src/, ajustar os imports (uma linha cada).
 *
 * Requisito de tsconfig: `resolveJsonModule: true` (Vite template já liga).
 */

import type { PersonagemBase } from '../types/game';
import type { Grau } from '../engine/mitigacao';

// ============================================================
// Tipos públicos
// ============================================================

export interface GrauTabela {
  pv_base: [number, number];
  ea_base: [number, number];
  def_base: [number, number];
  atk_base: [number, number];
  switch_ea_mult: number;
  flags?: string[];
}

export interface RulesGlobal {
  version: string;
  nome: string;
  arc: string;
  tabelas: { graus: Record<Grau | string, GrauTabela> };
  ajustes_vocacao: Record<string, unknown>;
  formulas: Record<string, unknown>;
  cores: Record<string, unknown>;
  shikigamis: Record<string, unknown>;
  ferramentas_amaldicoadas: Record<string, unknown>;
  raridade: Record<string, unknown>;
  nivel_luta: Record<string, unknown>;
  nivel_luta_curva: Record<string, unknown>;
  cartas: Record<string, unknown>;
  barreira_encomendada: Record<string, unknown>;
  pacto_vinculativo: Record<string, unknown>;
  itens: Record<string, unknown>;
  [key: string]: unknown;
}

export interface DeckSeedCharacter {
  id: string;
  name: string;
  file: string;
}

export interface DeckSeed {
  deck: string;
  nome: string;
  versao: string;
  arc: string;
  rules_ref: string;
  characters: DeckSeedCharacter[];
}

export interface ShikigamiToken {
  id: string;
  nome: string;
  subtipo: string;
  descricao: string;
  pv_token: number;
  def_token: number;
  dano_base: number;
  custo_invocacao_ea: number;
  custo_manutencao_ea_turno: number;
  penalidade_destruicao: {
    tipo: string;
    perda_ea: number;
    trava_turnos: number;
    nota: string;
  };
}

export interface ShikigamisSeed {
  deck: string;
  nome: string;
  versao: string;
  tipo: string;
  owner: string;
  regra: string;
  tokens: ShikigamiToken[];
  meta: {
    origem: string;
    total_tokens: number;
    invocador_padrao: string;
  };
}

// ============================================================
// Imports estáticos (Vite)
// ============================================================

import rulesGlobalRaw from '../../data/config/rules-global.json';
import morteFetoSeedRaw from '../../data/decks/morte-do-feto-seed.json';
import shikigamisSeedRaw from '../../data/decks/shikigamis-seed.json';
import yujiRaw from '../../data/characters/01-yuji-itadori-morte-feto.json';
import megumiRaw from '../../data/characters/02-megumi-fushiguro-morte-feto.json';
import nobaraRaw from '../../data/characters/03-nobara-kugisaki-morte-feto.json';
import nanamiRaw from '../../data/characters/04-kento-nanami-morte-feto.json';
import gojoRaw from '../../data/characters/05-satoru-gojo-primeira-temporada.json';
import yutaRaw from '../../data/characters/06-yuta-okkotsu-jjk0.json';
import getoRaw from '../../data/characters/07-suguru-geto.json';
import tojiRaw from '../../data/characters/08-toji-fushiguro.json';
import todoRaw from '../../data/characters/09-aoi-todo.json';
import inumakiRaw from '../../data/characters/10-toge-inumaki.json';
import pandaRaw from '../../data/characters/11-panda.json';
import makiRaw from '../../data/characters/12-maki-zenin.json';
import noritoshiRaw from '../../data/characters/13-noritoshi-kamo.json';
import momoRaw from '../../data/characters/14-momo-nishimiya.json';
import maiRaw from '../../data/characters/15-mai-zenin.json';
import kokichiRaw from '../../data/characters/16-kokichi-muta-mechamaru.json';
import miwaRaw from '../../data/characters/17-kasumi-miwa.json';
import hanamiRaw from '../../data/characters/18-hanami.json';
import kusakabeRaw from '../../data/characters/19-atsuya-kusakabe.json';
import yujiIntRaw from '../../data/characters/20-yuji-itadori-intercambio.json';
import megumiIntRaw from '../../data/characters/21-megumi-fushiguro-intercambio.json';
import nobaraIntRaw from '../../data/characters/22-nobara-kugisaki-intercambio.json';

// ============================================================
// Validação de ficha
// ============================================================

const SLOTS_OBRIGATORIOS = [
  '1_grau',
  '2_categoria_taxonomica',
  '3_pv_base',
  '4_ea_base',
  '5_def_base',
  '6_atk_base',
  '7_manipulacao_ea',
  '8_vocacao',
  '9_inventario',
  '10_removido',
  '11_estado_ea_switch',
  '12_nivel_luta',
] as const;

function validarPersonagem(raw: unknown, contexto: string): PersonagemBase {
  if (!raw || typeof raw !== 'object') {
    throw new Error(`loader: ${contexto} não é objeto`);
  }
  const r = raw as Record<string, unknown>;

  if (typeof r.id !== 'string' || !r.id) {
    throw new Error(`loader: ${contexto} sem "id"`);
  }
  if (typeof r.name !== 'string' || !r.name) {
    throw new Error(`loader: ${contexto} sem "name"`);
  }
  if (!r.schema_slots || typeof r.schema_slots !== 'object') {
    throw new Error(`loader: ${contexto} sem "schema_slots"`);
  }

  const slots = r.schema_slots as Record<string, unknown>;
  for (const k of SLOTS_OBRIGATORIOS) {
    if (!(k in slots)) {
      throw new Error(`loader: ${contexto} sem slot "${k}"`);
    }
  }

  const nb = r.nivel_barreira;
  if (typeof nb !== 'number' || nb < 0 || nb > 4) {
    throw new Error(
      `loader: ${contexto} nivel_barreira inválido (${String(nb)} — esperado 0..4)`
    );
  }

  if (!Array.isArray(r.skills)) {
    throw new Error(`loader: ${contexto} "skills" não é array`);
  }

  if (typeof r.pacto_vinculativo_usado !== 'boolean') {
    throw new Error(`loader: ${contexto} sem "pacto_vinculativo_usado"`);
  }
  if (typeof r.pacto_vinculativo_ativo !== 'boolean') {
    throw new Error(`loader: ${contexto} sem "pacto_vinculativo_ativo"`);
  }

  return r as unknown as PersonagemBase;
}

// ============================================================
// Cache + inicialização lazy das fichas
// ============================================================

interface FichaEntrada {
  raw: unknown;
  contexto: string;
  id_esperado: string;
}

const FICHAS_RAW: readonly FichaEntrada[] = [
  {
    raw: yujiRaw,
    contexto: '01-yuji-itadori-morte-feto.json',
    id_esperado: 'yuji-itadori-morte-feto',
  },
  {
    raw: megumiRaw,
    contexto: '02-megumi-fushiguro-morte-feto.json',
    id_esperado: 'megumi-fushiguro-morte-feto',
  },
  {
    raw: nobaraRaw,
    contexto: '03-nobara-kugisaki-morte-feto.json',
    id_esperado: 'nobara-kugisaki-morte-feto',
  },
  {
    raw: nanamiRaw,
    contexto: '04-kento-nanami-morte-feto.json',
    id_esperado: 'kento-nanami-morte-feto',
  },
  {
    raw: gojoRaw,
    contexto: '05-satoru-gojo-primeira-temporada.json',
    id_esperado: 'satoru-gojo-primeira-temporada',
  },
  {
    raw: yutaRaw,
    contexto: '06-yuta-okkotsu-jjk0.json',
    id_esperado: 'yuta-okkotsu-jjk0',
  },
  {
    raw: getoRaw,
    contexto: '07-suguru-geto.json',
    id_esperado: 'suguru-geto',
  },
  {
    raw: tojiRaw,
    contexto: '08-toji-fushiguro.json',
    id_esperado: 'toji-fushiguro',
  },
  {
    raw: todoRaw,
    contexto: '09-aoi-todo.json',
    id_esperado: 'aoi-todo',
  },
  {
    raw: inumakiRaw,
    contexto: '10-toge-inumaki.json',
    id_esperado: 'toge-inumaki',
  },
  {
    raw: pandaRaw,
    contexto: '11-panda.json',
    id_esperado: 'panda',
  },
  {
    raw: makiRaw,
    contexto: '12-maki-zenin.json',
    id_esperado: 'maki-zenin',
  },
  {
    raw: noritoshiRaw,
    contexto: '13-noritoshi-kamo.json',
    id_esperado: 'noritoshi-kamo',
  },
  {
    raw: momoRaw,
    contexto: '14-momo-nishimiya.json',
    id_esperado: 'momo-nishimiya',
  },
  {
    raw: maiRaw,
    contexto: '15-mai-zenin.json',
    id_esperado: 'mai-zenin',
  },
  {
    raw: kokichiRaw,
    contexto: '16-kokichi-muta-mechamaru.json',
    id_esperado: 'kokichi-muta-mechamaru',
  },
  {
    raw: miwaRaw,
    contexto: '17-kasumi-miwa.json',
    id_esperado: 'kasumi-miwa',
  },
  {
    raw: hanamiRaw,
    contexto: '18-hanami.json',
    id_esperado: 'hanami',
  },
  {
    raw: kusakabeRaw,
    contexto: '19-atsuya-kusakabe.json',
    id_esperado: 'atsuya-kusakabe',
  },
  {
    raw: yujiIntRaw,
    contexto: '20-yuji-itadori-intercambio.json',
    id_esperado: 'yuji-itadori-intercambio',
  },
  {
    raw: megumiIntRaw,
    contexto: '21-megumi-fushiguro-intercambio.json',
    id_esperado: 'megumi-fushiguro-intercambio',
  },
  {
    raw: nobaraIntRaw,
    contexto: '22-nobara-kugisaki-intercambio.json',
    id_esperado: 'nobara-kugisaki-intercambio',
  },
];

let _fichas: PersonagemBase[] | null = null;
let _fichasPorId: Map<string, PersonagemBase> | null = null;

function inicializarFichas(): void {
  if (_fichas && _fichasPorId) return;

  const fichas: PersonagemBase[] = [];
  const mapa = new Map<string, PersonagemBase>();

  for (const { raw, contexto, id_esperado } of FICHAS_RAW) {
    const ficha = validarPersonagem(raw, contexto);
    if (ficha.id !== id_esperado) {
      throw new Error(
        `loader: ${contexto} tem id "${ficha.id}" mas esperado "${id_esperado}"`
      );
    }
    fichas.push(ficha);
    mapa.set(ficha.id, ficha);
  }

  _fichas = fichas;
  _fichasPorId = mapa;
}

// ============================================================
// Getters públicos
// ============================================================

/** Rules globais (tabelas, fórmulas, cores, cartas, etc.). */
export function getRulesGlobal(): RulesGlobal {
  return rulesGlobalRaw as unknown as RulesGlobal;
}

/** Manifesto do deck morte-do-feto-seed. */
export function getMorteFetoSeed(): DeckSeed {
  return morteFetoSeedRaw as unknown as DeckSeed;
}

/** Seed de shikigamis (4 tokens das Dez Sombras). */
export function getShikigamisSeed(): ShikigamisSeed {
  return shikigamisSeedRaw as unknown as ShikigamisSeed;
}

/**
 * Todas as 5 fichas em ordem canônica (01..05).
 * Retorna array novo, mas os objetos internos são referência ao cache —
 * NÃO MUTAR. Se precisar editar, clone antes (`structuredClone(ficha)`).
 */
export function getTodasFichas(): PersonagemBase[] {
  inicializarFichas();
  return [...(_fichas as PersonagemBase[])];
}

/**
 * Ficha por id (ex: "yuji-itadori-morte-feto").
 * Lança Error com a lista de ids disponíveis se não encontrada.
 */
export function getFicha(id: string): PersonagemBase {
  inicializarFichas();
  const ficha = _fichasPorId!.get(id);
  if (!ficha) {
    const disponiveis = [..._fichasPorId!.keys()].join(', ');
    throw new Error(
      `loader: ficha "${id}" não encontrada. Disponíveis: ${disponiveis}`
    );
  }
  return ficha;
}

/** Lista os ids disponíveis (ordem canônica). */
export function listarIdsFichas(): string[] {
  inicializarFichas();
  return [..._fichasPorId!.keys()];
}

/**
 * Verifica integridade de todos os arquivos (valida fichas + checa
 * campos-chave dos outros). Retorna `{ ok, erros }`.
 * Útil pra rodar 1× no boot da app e logar problemas cedo.
 */
export function validarTudo(): { ok: boolean; erros: string[] } {
  const erros: string[] = [];

  try {
    inicializarFichas();
  } catch (e) {
    erros.push(e instanceof Error ? e.message : String(e));
  }

  try {
    const rg = getRulesGlobal();
    if (!rg.version) erros.push('rules-global: sem "version"');
    if (!rg.tabelas?.graus) erros.push('rules-global: sem "tabelas.graus"');
  } catch (e) {
    erros.push(e instanceof Error ? e.message : String(e));
  }

  try {
    const seed = getMorteFetoSeed();
    if (!Array.isArray(seed.characters) || seed.characters.length !== 5) {
      erros.push(
        `morte-do-feto-seed: characters deveria ter 5 itens (tem ${seed.characters?.length})`
      );
    }
  } catch (e) {
    erros.push(e instanceof Error ? e.message : String(e));
  }

  try {
    const sh = getShikigamisSeed();
    if (!Array.isArray(sh.tokens) || sh.tokens.length !== 4) {
      erros.push(
        `shikigamis-seed: tokens deveria ter 4 itens (tem ${sh.tokens?.length})`
      );
    }
  } catch (e) {
    erros.push(e instanceof Error ? e.message : String(e));
  }

  return { ok: erros.length === 0, erros };
}

// ============================================================
// Slot 16 — validação dos 9 atributos / categoria
// ============================================================
export const CATEGORIAS_FEITICEIRO = ['Feiticeiro', 'Restrição Celestial', 'Congênita', 'Receptáculo', 'Corpo Amaldiçoado', 'Espírito Amaldiçoado'] as const;

export function validarNoveAtributos(raw: unknown): string[] {
  const erros: string[] = [];
  if (!raw || typeof raw !== 'object') return ['atributos_9 ausente'];
  const r = raw as Record<string, unknown>;
  for (const k of ['controle_ea', 'forca_bruta', 'tecnica_de_luta', 'habilidade_armas', 'alma', 'energia_amaldicoada', 'nucleo_switch', 'tecnicas_barreira', 'precisao_ea', 'probabilidade_kokusen']) {
    const v = r[k];
    if (typeof v !== 'number' || !Number.isFinite(v) || v < 0 || v > 10) erros.push(`atributo ${k} fora da escala (${String(v)})`);
  }
  return erros;
}

export function validarCategoriaFeiticeiro(v: unknown): boolean {
  return typeof v === 'string' && (CATEGORIAS_FEITICEIRO as readonly string[]).includes(v);
}

export function validarAtributosDasFichas(): string[] {
  const erros: string[] = [];
  for (const f of getTodasFichas()) {
    const a = (f as unknown as Record<string, unknown>).atributos_9;
    if (a !== undefined) for (const e of validarNoveAtributos(a)) erros.push(`${f.id}: ${e}`);
  }
  return erros;
}
