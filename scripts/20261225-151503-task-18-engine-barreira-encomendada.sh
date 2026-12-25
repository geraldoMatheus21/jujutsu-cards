#!/usr/bin/env bash
# task-18-write.sh — cria src/engine/deck.ts
set -euo pipefail

echo "==> task-18-write: engine/deck.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/deck.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Sistema de deck de cartas — Jujutsu Cards.
 *
 * Cada feiticeiro tem o próprio deck (cartas da sua lore).
 * Tipos com distribuivel=true podem ser distribuídos entre jogadores
 * nos turnos; tipos exclusivos (tecnica_inata, reversao, invocacao,
 * dominio) ficam só no deck do dono.
 *
 * Distribuição por turno (rules-global.cartas.distribuicao.por_turno):
 *   - 3 cartas de arte_marcial/esquiva
 *   - 1 carta de outro tipo distribuível
 *   - exclusivas nunca entram
 *
 * Todas as funções são puras (não mutam entrada) e aceitam `rng`
 * injetável (default Math.random) para testes determinísticos.
 */

import rulesGlobal from '../../data/config/rules-global.json';

export type CartaTipo =
  | 'arte_marcial'
  | 'esquiva'
  | 'ferramenta'
  | 'jujutsu'
  | 'reacao'
  | 'condicao'
  | 'tecnica_inata'
  | 'reversao'
  | 'invocacao'
  | 'dominio';

export type Raridade = 1 | 2 | 3 | 4 | 5 | 6 | 7;

export type Rng = () => number;

export interface Carta {
  id: string;
  nome: string;
  tipo: CartaTipo;
  subtipo?: string;
  raridade: Raridade;
  efeito: Record<string, unknown>;
}

export interface Deck {
  cartas: Carta[];
}

export interface DistribuicaoTurno {
  /** Até 3 cartas (arte_marcial ou esquiva). */
  golpes: Carta[];
  /** Até 1 carta de qualquer outro tipo distribuível. */
  outros: Carta[];
  /** Cartas que sobraram no pool (mesma ordem do pool original). */
  pool_restante: Carta[];
}

export interface SaqueResultado {
  sacadas: Carta[];
  deck: Deck;
}

/** Fisher-Yates puro. Não muta `arr`. */
export function embaralhar<T>(arr: T[], rng: Rng = Math.random): T[] {
  const out = [...arr];
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(rng() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

/** Cria um deck embaralhado a partir do catálogo de cartas do personagem. */
export function criarDeck(cartas: Carta[], rng: Rng = Math.random): Deck {
  return { cartas: embaralhar(cartas, rng) };
}

/** Retira N cartas do topo do deck. Puro: retorna novo deck. */
export function sacarTopo(deck: Deck, n: number): SaqueResultado {
  const k = Math.max(0, Math.min(n, deck.cartas.length));
  return {
    sacadas: deck.cartas.slice(0, k),
    deck: { cartas: deck.cartas.slice(k) },
  };
}

function tiposDistribuiveis(): Set<CartaTipo> {
  const tipos = (rulesGlobal as any).cartas?.tipos ?? {};
  const set = new Set<CartaTipo>();
  for (const [nome, cfg] of Object.entries(tipos)) {
    if ((cfg as any)?.distribuivel === true) set.add(nome as CartaTipo);
  }
  return set;
}

function porTurnoConfig(): { golpes: number; outros: number } {
  const p = (rulesGlobal as any).cartas?.distribuicao?.por_turno ?? {};
  return {
    golpes:
      typeof p.arte_marcial_ou_esquiva === 'number' ? p.arte_marcial_ou_esquiva : 3,
    outros: typeof p.outro_tipo === 'number' ? p.outro_tipo : 1,
  };
}

/** `true` se o tipo da carta pode ser distribuído entre jogadores. */
export function podeDistribuir(carta: Carta): boolean {
  return tiposDistribuiveis().has(carta.tipo);
}

function ehGolpe(t: CartaTipo): boolean {
  return t === 'arte_marcial' || t === 'esquiva';
}

/**
 * Distribui cartas do pool conforme a regra do turno:
 * 3 de arte_marcial/esquiva + 1 de outro tipo distribuível.
 * Tipos exclusivos (não distribuíveis) são ignorados — permanecem no
 * pool_restante intactos. Se o pool não tem cartas suficientes, devolve
 * menos cartas (sem erro).
 */
export function distribuirTurno(pool: Carta[], rng: Rng = Math.random): DistribuicaoTurno {
  const dist = tiposDistribuiveis();
  const cfg = porTurnoConfig();

  const elegiveis = embaralhar(
    pool.filter((c) => dist.has(c.tipo)),
    rng
  );

  const golpes: Carta[] = [];
  const outros: Carta[] = [];

  for (const c of elegiveis) {
    if (ehGolpe(c.tipo)) {
      if (golpes.length < cfg.golpes) golpes.push(c);
    } else {
      if (outros.length < cfg.outros) outros.push(c);
    }
    if (golpes.length === cfg.golpes && outros.length === cfg.outros) break;
  }

  const entregues = new Set<Carta>([...golpes, ...outros]);
  return {
    golpes,
    outros,
    pool_restante: pool.filter((c) => !entregues.has(c)),
  };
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