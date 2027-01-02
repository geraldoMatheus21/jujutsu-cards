/**
 * Modelagem de tipos do combate e jogador — Jujutsu Cards (task 33).
 *
 * Consumido por:
 *   - task 34 (engine/turno.ts)
 *   - task 35 (engine/acao.ts)
 *   - task 36 (engine/partida.ts)
 *   - task 39/40 (UI — PainelJogador, ArenaCombate)
 *
 * Sem `any`. Reusa tipos de engine/ onde aplicável.
 */

import type { Grau } from '../engine/mitigacao';
import type { SwitchEstado } from '../engine/switchEa';
import type { TorcerStatus } from '../engine/torcer';
import type { Barreira } from '../engine/barreiraEncomendada';
import type { Carta } from '../engine/deck';
import type { Prego } from '../engine/prego';

// ============================================================
// Identificação
// ============================================================

export type IdJogador = 'p1' | 'p2';

/** Retorna o id do oponente (o outro jogador). */
export function oponenteDe(id: IdJogador): IdJogador {
  return id === 'p1' ? 'p2' : 'p1';
}

// ============================================================
// Fases do turno (task 34)
// ============================================================

export type FaseTurno =
  | 'inicio'
  | 'compra'
  | 'acao'
  | 'resolucao'
  | 'fim';

/** Ordem canônica das fases. Task 34 usa isto para avançar. */
export const FASES_ORDEM: readonly FaseTurno[] = [
  'inicio',
  'compra',
  'acao',
  'resolucao',
  'fim',
];

// ============================================================
// Ficha base do personagem (espelha JSON em data/characters/)
// ============================================================

export interface PersonagemBase {
  id: string;
  name: string;
  arc?: string;
  schema_slots: {
    '1_grau': Grau;
    '2_categoria_taxonomica': string[];
    '3_pv_base': number;
    '4_ea_base': number;
    '5_def_base': number;
    '6_atk_base': number;
    '7_manipulacao_ea': string;
    '8_vocacao': string[];
    '9_inventario': {
      weapon_slots: number;
      equipped_weapon: string | null;
      deck_capacity: string;
      pending_tasks: string[];
    };
    '10_removido': null;
    '11_estado_ea_switch': {
      ui_control: string;
      default_state: SwitchEstado;
      targets: string[];
    };
    '12_nivel_luta': string;
  };
  nivel_barreira: 0 | 1 | 2 | 3 | 4;
  skills: Array<{
    id: string;
    nome: string;
    descricao: string;
    efeito: Record<string, unknown>;
  }>;
  pacto_vinculativo_usado: boolean;
  pacto_vinculativo_ativo: boolean;
  pacto_vinculativo_permanente?: boolean;
}

// ============================================================
// Stats efetivos (após switch EA)
// ============================================================

export interface StatsEfetivos {
  pv_base: number;
  ea_base: number;
  def_base: number;
  atk_base: number;
}

// ============================================================
// Status contínuo (cartas de condição — task 31)
// ============================================================

export interface StatusAtivo {
  id_carta: string;
  nome: string;
  conjurador: IdJogador;
  duracao_restante: number;
  modificadores: Record<string, number | boolean>;
  custo_manutencao_ea?: number;
  dreno_ea_por_turno?: number;
}

// ============================================================
// Jogador em combate
// ============================================================

export interface JogadorEstado {
  id_jogador: IdJogador;
  ficha: PersonagemBase;

  // Recursos atuais
  pv_atual: number;
  pv_max: number;
  ea_atual: number;
  ea_max: number;
  /** Alma em 4 segmentos (Slot 12) — derivado de pv_atual/pv_max. */
  alma_segmentos?: number;

  // Switch EA (foguinho) e stats derivados (cacheados)
  estado_foguinho: SwitchEstado;
  stats_efetivos: StatsEfetivos;
  mugen_ativo: boolean;
  custo_ea_mult: number;

  // Mecânicas específicas
  /** Pregos cravados NESTE jogador (como alvo). */
  pregos_cravados: Prego[];
  /** Status Torcer ativo neste jogador (ou null). */
  status_torcer: TorcerStatus | null;
  /** Barreira ativa (ou null). */
  barreira: Barreira | null;
  /** Status contínuos aplicados especificamente neste jogador. */
  status_ativos: StatusAtivo[];

  // Cartas
  cartas_mao: Carta[];
  pilha_compra: Carta[];
  pilha_descarte: Carta[];
  ferramenta_equipada?: Carta | null;

  // Pacto vinculativo (estado por partida)
  pacto_usado: boolean;
  pacto_ativo: boolean;
  pacto_permanente: boolean;
}

// ============================================================
// Log de combate
// ============================================================

export type TipoEventoLog =
  | 'inicio_partida'
  | 'inicio_turno'
  | 'fim_turno'
  | 'compra'
  | 'acao'
  | 'dano'
  | 'cura'
  | 'ea_gasto'
  | 'ea_ganho'
  | 'barreira'
  | 'torcer'
  | 'prego'
  | 'pacto'
  | 'status'
  | 'vitoria';

export interface LogEntry {
  turno: number;
  fase: FaseTurno;
  tipo: TipoEventoLog;
  mensagem: string;
  autor?: IdJogador;
  alvo?: IdJogador;
  payload?: Record<string, number | string | boolean | null>;
}

// ============================================================
// Estado da partida
// ============================================================

export interface PartidaEstado {
  id_partida: string;
  turno_atual: number;
  fase_atual: FaseTurno;
  jogador_ativo: IdJogador;
  /** Sempre oponenteDe(jogador_ativo) — o motor mantém em sincronia. */
  oponente: IdJogador;
  jogadores: {
    p1: JogadorEstado;
    p2: JogadorEstado;
  };
  /** Status globais (afetam ambos — cartas de condição). */
  status_globais: StatusAtivo[];
  log_combate: LogEntry[];
  vencedor: IdJogador | null;
  encerrada: boolean;
  distancia?: number;
  /** Cadencia de movimento 3-3-3-5 (Slot 09). */
  pontos_movimento?: number;
  posicao_hex?: { p1: { q: number; r: number }; p2: { q: number; r: number } };
}

// ============================================================
// Config de partida (usada por task 36 ao inicializar)
// ============================================================

export interface PartidaConfig {
  id_partida: string;
  ficha_p1: PersonagemBase;
  ficha_p2: PersonagemBase;
  deck_p1?: Carta[];
  deck_p2?: Carta[];
  ferramenta_p1?: Carta | null;
  ferramenta_p2?: Carta | null;
}

// ============================================================
// Ações (task 35 — antecipação de tipos)
// ============================================================

export type TipoAcao =
  | 'ataque_basico'
  | 'arte_marcial'
  | 'tecnica'
  | 'esquiva'
  | 'usar_item'
  | 'usar_barreira'
  | 'usar_torcer'
  | 'atirar_prego'
  | 'grampo'
  | 'boneco_de_palha'
  | 'usar_reacao'
  | 'ativar_pacto'
  | 'passar';

export interface IntencaoAcao {
  tipo: TipoAcao;
  /** ID da carta usada (quando aplicável). */
  carta_id?: string;
  /** Alvo (default: o oponente). */
  alvo_id?: IdJogador;
  /** Parâmetros extras (ex: com_ea, alcance). */
  parametros?: Record<string, unknown>;
}

export interface ResultadoAcao {
  ok: boolean;
  /** Motivo de falha (quando ok=false). */
  motivo?: string;
  /** Novo estado da partida após a ação. */
  partida: PartidaEstado;
  /** Logs detalhados da ação (vão pro log_combate). */
  logs: LogEntry[];
}

export interface Deslocamento {
  tipo: 'empurrar' | 'puxar' | 'avancar' | 'recuar';
  casas: number;
}


// ============================================================
// Alma em 4 segmentos (Slot 12)
// ============================================================

export function segmentosAlma(pv_atual: number, pv_max: number): number {
  if (pv_max <= 0 || pv_atual <= 0) return 0;
  return Math.min(4, Math.max(1, Math.ceil((pv_atual / pv_max) * 4)));
}

export function almaPct(pv_atual: number, pv_max: number): number {
  if (pv_max <= 0) return 0;
  return Math.max(0, Math.min(1, pv_atual / pv_max));
}

// ============================================================
// Slot 16 — Categorias de feiticeiro e os 9 atributos
// ============================================================
export type CategoriaFeiticeiro = 'Feiticeiro' | 'Restrição Celestial' | 'Congênita' | 'Receptáculo' | 'Corpo Amaldiçoado' | 'Espírito Amaldiçoado';

export interface NoveAtributos {
  controle_ea: number;
  forca_bruta: number;
  tecnica_de_luta: number;
  habilidade_armas: number;
  alma: number;
  energia_amaldicoada: number;
  nucleo_switch: number;
  tecnicas_barreira: number;
  precisao_ea: number;
  probabilidade_kokusen: number;
}

export const CAMPOS_ATRIBUTOS_9 = [
  'controle_ea', 'forca_bruta', 'tecnica_de_luta', 'habilidade_armas', 'alma',
  'energia_amaldicoada', 'nucleo_switch', 'tecnicas_barreira', 'precisao_ea',
] as const;

export const ESCALA_ATRIBUTOS = { min: 0, max: 10 } as const;
export type DezAtributos = NoveAtributos;
export const CAMPOS_ATRIBUTOS_10 = [...CAMPOS_ATRIBUTOS_9, 'probabilidade_kokusen'] as const;

export const ESCALA_NIVEL: Record<string, number> = {
  zero: 0, '4º grau': 1, '3º grau': 2, '2º grau': 3, 'semi-1º grau': 4, '1º grau': 5, especial: 6, 'especial calamidade': 7, s: 8,
};

export function nivelParaNumero(nivel: string): number {
  const k = nivel.trim().toLowerCase();
  return ESCALA_NIVEL[k] ?? NaN;
}

// ---- campos dos sistemas (merge de interface) ----
export interface JogadorEstado {
  dominio_simples?: { carga: number; turnos: number; ativo: boolean } | null;
  amplificacao?: { ativa: boolean; usada: boolean; grau: number } | null;
  dedo_sukuna?: { consumidos: number; ultimo_round: number; possessao_restante: number } | null;
  inventario_sombra?: string[];
}

export interface PartidaEstado {
  dominio?: { arquetipo: 1 | 2 | 3; ativo: boolean; turnos: number; alvos: string[]; custo_ea: number } | null;
  barreiras_v2?: Array<{ dono: string; tipo: string; hp_max: number; hp_atual: number; ativa: boolean; nivel: number }>;
}