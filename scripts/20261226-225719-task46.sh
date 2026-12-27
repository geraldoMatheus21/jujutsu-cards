#!/usr/bin/env bash
# task-46-write.sh — cria src/engine/shikigami.ts
set -euo pipefail

echo "==> task-46-write: engine/shikigami.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/shikigami.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Motor de Shikigamis — Jujutsu Cards (task 46).
 *
 * Ciclo de vida dos tokens das Dez Sombras (Cão Divino, Nue, Sapo, Orochi)
 * conforme data/decks/shikigamis-seed.json e rules-global.shikigamis:
 *
 *   - Token de deck (não é ficha). Sem estado_ea_switch próprio.
 *   - Depende 100% do invocador: EA + switch (estado_foguinho) dele.
 *   - Invocação consome custo_invocacao_ea * custo_ea_mult do invocador.
 *   - Manutenção por turno consome custo_manutencao_ea_turno de cada token.
 *     Se a EA não cobre, destrói os mais caros até caber, aplicando
 *     penalidade_destruicao (perda_ea + trava_turnos) em cada um.
 *   - Recolhimento devolve o token ao deck sem penalidade.
 *   - Destruição forçada (por efeito externo) aplica penalidade + trava.
 *
 * Módulo puro: recebe estado explícito, retorna estado novo.
 * A integração em JogadorEstado/PartidaEstado acontece na task 50.
 */

import type { IdJogador, JogadorEstado } from '../types/game';

// ============================================================
// Tipos
// ============================================================

/** Um token do seed (data/decks/shikigamis-seed.json). */
export interface ShikigamiSeed {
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
    nota?: string;
  };
}

/** Wrapper do arquivo de seed (útil pra tipar loaders). */
export interface ShikigamisSeedDeck {
  deck: string;
  nome: string;
  regra?: string;
  tokens: ShikigamiSeed[];
  meta?: {
    origem: string;
    total_tokens: number;
    invocador_padrao: string;
  };
}

/** Token vivo em campo. */
export interface ShikigamiToken {
  /** id do seed (ex.: 'sh-orochi') */
  id: string;
  nome: string;
  /** invocador — fonte única de EA e switch */
  invocador: IdJogador;
  pv_atual: number;
  pv_max: number;
  def: number;
  dano_base: number;
  custo_manutencao_ea_turno: number;
  /** turnos já vividos em campo (informativo) */
  turnos_em_campo: number;
}

/**
 * Estado agregado dos shikigamis de uma partida.
 * Tokens de ambos os duelistas convivem aqui; cada token carrega `invocador`.
 * `travas[seedId]` = turnos restantes de trava de re-invocação (0/ausente = livre).
 */
export interface ShikigamiEstado {
  tokens: ShikigamiToken[];
  travas: Record<string, number>;
}

export interface ResultadoInvocacao {
  ok: boolean;
  motivo?: string;
  estado: ShikigamiEstado;
  ea_invocador_depois?: number;
  token?: ShikigamiToken;
}

export interface ResultadoManutencao {
  ok: boolean;
  estado: ShikigamiEstado;
  /** total gasto (manutenção + penalidades) */
  ea_gasto: number;
  /** EA final do invocador */
  ea_invocador_depois: number;
  destruidos: ShikigamiToken[];
  motivo?: string;
}

export interface ResultadoAtaqueToken {
  ok: boolean;
  motivo?: string;
  token_id?: string;
  dano_bruto?: number;
}

export interface ResultadoRecolhimento {
  ok: boolean;
  motivo?: string;
  estado: ShikigamiEstado;
}

export interface ResultadoDestruicaoForcada {
  ok: boolean;
  motivo?: string;
  estado: ShikigamiEstado;
  perda_ea: number;
  trava_turnos: number;
}

// ============================================================
// Estado inicial / utilidades
// ============================================================

export function estadoShikigamiVazio(): ShikigamiEstado {
  return { tokens: [], travas: {} };
}

export function indexarSeeds(
  seeds: ShikigamiSeed[]
): Record<string, ShikigamiSeed> {
  const idx: Record<string, ShikigamiSeed> = {};
  for (const s of seeds) idx[s.id] = s;
  return idx;
}

// ============================================================
// Helpers privados
// ============================================================

function switchLigado(j: JogadorEstado): boolean {
  // SwitchEstado é 'on' | 'off' (src/engine/switchEa.ts).
  // Se o shape mudar, trocar aqui (único ponto do módulo).
  return j.estado_foguinho === 'on';
}

function temMestreDeShikigami(j: JogadorEstado): boolean {
  const voc = j.ficha.schema_slots['8_vocacao'] ?? [];
  return voc.includes('Mestre de Shikigami');
}

function tokenAtivoPorId(
  estado: ShikigamiEstado,
  seedId: string
): ShikigamiToken | undefined {
  return estado.tokens.find((t) => t.id === seedId);
}

function travaAtual(estado: ShikigamiEstado, seedId: string): number {
  return estado.travas[seedId] ?? 0;
}

// ============================================================
// Invocação
// ============================================================

export function podeInvocar(
  invocador: JogadorEstado,
  estado: ShikigamiEstado,
  seed: ShikigamiSeed
): { ok: boolean; motivo?: string } {
  if (!temMestreDeShikigami(invocador)) {
    return { ok: false, motivo: 'vocacao_sem_mestre_de_shikigami' };
  }
  if (!switchLigado(invocador)) {
    return { ok: false, motivo: 'switch_desligado' };
  }
  if (tokenAtivoPorId(estado, seed.id)) {
    return { ok: false, motivo: 'token_ja_ativo' };
  }
  const trava = travaAtual(estado, seed.id);
  if (trava > 0) {
    return { ok: false, motivo: `trava_ativa (${trava} turno(s))` };
  }
  const custo = seed.custo_invocacao_ea * invocador.custo_ea_mult;
  if (invocador.ea_atual < custo) {
    return {
      ok: false,
      motivo: `ea_insuficiente (necessário=${custo.toFixed(2)}, atual=${invocador.ea_atual.toFixed(2)})`,
    };
  }
  return { ok: true };
}

export function invocar(
  invocador: JogadorEstado,
  estado: ShikigamiEstado,
  seed: ShikigamiSeed
): ResultadoInvocacao {
  const check = podeInvocar(invocador, estado, seed);
  if (!check.ok) {
    return { ok: false, motivo: check.motivo, estado };
  }
  const custo = seed.custo_invocacao_ea * invocador.custo_ea_mult;
  const token: ShikigamiToken = {
    id: seed.id,
    nome: seed.nome,
    invocador: invocador.id_jogador,
    pv_atual: seed.pv_token,
    pv_max: seed.pv_token,
    def: seed.def_token,
    dano_base: seed.dano_base,
    custo_manutencao_ea_turno: seed.custo_manutencao_ea_turno,
    turnos_em_campo: 0,
  };
  const novo: ShikigamiEstado = {
    ...estado,
    tokens: [...estado.tokens, token],
  };
  return {
    ok: true,
    estado: novo,
    ea_invocador_depois: invocador.ea_atual - custo,
    token,
  };
}

// ============================================================
// Manutenção por turno
// ============================================================

/**
 * Cobra custo_manutencao_ea_turno * custo_ea_mult de cada token do invocador.
 *
 * Se ea_atual cobre o total → paga tudo, incrementa turnos_em_campo.
 * Senão → destrói o token mais caro primeiro (empate: mais antigo), aplica
 * penalidade_destruicao (perda_ea + trava_turnos), re-checa, repete até
 * caber ou zerar. EA nunca fica negativa (clamp em 0).
 */
export function manutencaoTurno(
  invocador: JogadorEstado,
  estado: ShikigamiEstado,
  seedsById: Record<string, ShikigamiSeed>
): ResultadoManutencao {
  const meus = estado.tokens.filter(
    (t) => t.invocador === invocador.id_jogador
  );
  const outros = estado.tokens.filter(
    (t) => t.invocador !== invocador.id_jogador
  );

  if (meus.length === 0) {
    return {
      ok: true,
      estado,
      ea_gasto: 0,
      ea_invocador_depois: invocador.ea_atual,
      destruidos: [],
    };
  }

  let ea_rem = invocador.ea_atual;
  const restantes: ShikigamiToken[] = [...meus];
  const destruidos: ShikigamiToken[] = [];
  const travas = { ...estado.travas };

  while (restantes.length > 0) {
    const total = restantes.reduce(
      (acc, t) =>
        acc + t.custo_manutencao_ea_turno * invocador.custo_ea_mult,
      0
    );
    if (ea_rem >= total) {
      ea_rem -= total;
      break;
    }
    // Ordena por custo desc, empate por mais antigo (turnos_em_campo desc)
    restantes.sort((a, b) => {
      const c = b.custo_manutencao_ea_turno - a.custo_manutencao_ea_turno;
      if (c !== 0) return c;
      return b.turnos_em_campo - a.turnos_em_campo;
    });
    const alvo = restantes.shift()!;
    destruidos.push(alvo);
    const seed = seedsById[alvo.id];
    if (seed) {
      ea_rem = Math.max(0, ea_rem - seed.penalidade_destruicao.perda_ea);
      travas[alvo.id] =
        (travas[alvo.id] ?? 0) + seed.penalidade_destruicao.trava_turnos;
    }
  }

  const vivos = restantes.map((t) => ({
    ...t,
    turnos_em_campo: t.turnos_em_campo + 1,
  }));

  return {
    ok: true,
    estado: {
      ...estado,
      tokens: [...outros, ...vivos],
      travas,
    },
    ea_gasto: invocador.ea_atual - ea_rem,
    ea_invocador_depois: ea_rem,
    destruidos,
  };
}

// ============================================================
// Ataque com token
// ============================================================

/**
 * Devolve o dano bruto do token (token.dano_base). Mitigação fica com o
 * chamador (acao.ts via task 50) — este módulo não duplica mitigarComSwitch.
 */
export function atacarComToken(
  estado: ShikigamiEstado,
  tokenId: string
): ResultadoAtaqueToken {
  const token = estado.tokens.find((t) => t.id === tokenId);
  if (!token) return { ok: false, motivo: 'token_nao_encontrado' };
  return { ok: true, token_id: tokenId, dano_bruto: token.dano_base };
}

// ============================================================
// Recolhimento ao deck (sem penalidade)
// ============================================================

export function recolher(
  estado: ShikigamiEstado,
  tokenId: string
): ResultadoRecolhimento {
  const idx = estado.tokens.findIndex((t) => t.id === tokenId);
  if (idx < 0) {
    return { ok: false, motivo: 'token_nao_encontrado', estado };
  }
  const tokens = estado.tokens.filter((_, i) => i !== idx);
  return { ok: true, estado: { ...estado, tokens } };
}

// ============================================================
// Destruição forçada (por efeito externo)
// ============================================================

export function destruirForcado(
  estado: ShikigamiEstado,
  tokenId: string,
  seedsById: Record<string, ShikigamiSeed>
): ResultadoDestruicaoForcada {
  const idx = estado.tokens.findIndex((t) => t.id === tokenId);
  if (idx < 0) {
    return {
      ok: false,
      motivo: 'token_nao_encontrado',
      estado,
      perda_ea: 0,
      trava_turnos: 0,
    };
  }
  const token = estado.tokens[idx];
  const seed = seedsById[token.id];
  if (!seed) {
    return {
      ok: false,
      motivo: `seed_nao_encontrado (${token.id})`,
      estado,
      perda_ea: 0,
      trava_turnos: 0,
    };
  }
  const tokens = estado.tokens.filter((_, i) => i !== idx);
  const travas = {
    ...estado.travas,
    [token.id]:
      (estado.travas[token.id] ?? 0) + seed.penalidade_destruicao.trava_turnos,
  };
  return {
    ok: true,
    estado: { ...estado, tokens, travas },
    perda_ea: seed.penalidade_destruicao.perda_ea,
    trava_turnos: seed.penalidade_destruicao.trava_turnos,
  };
}

// ============================================================
// Decremento de travas (chamado no início do turno do invocador)
// ============================================================

export function decrementarTravas(estado: ShikigamiEstado): ShikigamiEstado {
  const travas: Record<string, number> = {};
  for (const [id, n] of Object.entries(estado.travas)) {
    const v = Math.max(0, n - 1);
    if (v > 0) travas[id] = v;
  }
  return { ...estado, travas };
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"