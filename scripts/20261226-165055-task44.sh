#!/usr/bin/env bash
# task-44-write.sh — cria src/engine/posicionamento.ts
set -euo pipefail

echo "==> task-44-write: engine/posicionamento.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/posicionamento.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Sistema de posicionamento em grid linear — Jujutsu Cards (task 44).
 *
 * Distância em casas entre os dois duelistas: 0 (corpo a corpo) até
 * ARENA_MAX (12). Todas as funções são puras — recebem `distancia`
 * explícita por parâmetro, não armazenam estado.
 *
 * A integração com JogadorEstado/PartidaEstado (campo `posicao`) acontece
 * na task 45, quando `acao.ts` chamar essas funções.
 *
 * Alcances canônicos (rules-global.cartas.artes_marciais.alcances_validos):
 *   - 'corpo-a-corpo' → 0..1
 *   - 'curta'         → 1..2
 *   - 'media'         → 3..5
 *   - 'longa'         → 6..12
 *   - 'casas'         → exatamente N (usa parâmetro `casas_exatas`)
 *
 * "Limite da barreira ativa" = ARENA_MAX (12). Se um dia a barreira tiver
 * posição própria, é estender as funções com um param `barreira_max`.
 */

// ============================================================
// Constantes
// ============================================================

export const ARENA_MIN = 0;
export const ARENA_MAX = 12;

export type Alcance = 'corpo-a-corpo' | 'curta' | 'media' | 'longa' | 'casas';

export const ALCANCES: readonly Alcance[] = [
  'corpo-a-corpo',
  'curta',
  'media',
  'longa',
  'casas',
];

/** Faixa de distância (inclusiva) para cada alcance. 'casas' é dinâmico. */
const FAIXAS: Record<Exclude<Alcance, 'casas'>, [number, number]> = {
  'corpo-a-corpo': [0, 1],
  curta: [1, 2],
  media: [3, 5],
  longa: [6, 12],
};

// ============================================================
// Validação e criação
// ============================================================

export function distanciaValida(d: number): boolean {
  return Number.isFinite(d) && d >= ARENA_MIN && d <= ARENA_MAX;
}

/** Cria uma distância inicial (clamp em [ARENA_MIN, ARENA_MAX]). */
export function criarDistanciaInicial(d: number = 1): number {
  return clamp(d);
}

function clamp(d: number): number {
  if (!Number.isFinite(d)) return ARENA_MIN;
  return Math.max(ARENA_MIN, Math.min(ARENA_MAX, d));
}

// ============================================================
// Validação de alcance
// ============================================================

/**
 * Está em alcance? `alcance` deve ser um dos ALCANCES. Para 'casas',
 * `casas_exatas` precisa ser informado (default 0).
 * Lança se `alcance` for inválido.
 */
export function emAlcance(
  alcance: string,
  distancia: number,
  casas_exatas: number = 0
): boolean {
  if (!ALCANCES.includes(alcance as Alcance)) {
    throw new Error(
      `posicionamento: alcance inválido "${alcance}" (use: ${ALCANCES.join(', ')})`
    );
  }
  if (!distanciaValida(distancia)) return false;

  if (alcance === 'casas') {
    return distancia === casas_exatas;
  }

  const [min, max] = FAIXAS[alcance as Exclude<Alcance, 'casas'>];
  return distancia >= min && distancia <= max;
}

/**
 * Retorna a faixa [min, max] de um alcance. 'casas' retorna null
 * (é dinâmico). Útil pra UI (régua) e pra mensagens de erro.
 */
export function faixaDoAlcance(alcance: Alcance): [number, number] | null {
  if (alcance === 'casas') return null;
  return FAIXAS[alcance];
}

// ============================================================
// Deslocamento (base)
// ============================================================

/**
 * Aplica `delta` à distância, respeitando [ARENA_MIN, ARENA_MAX].
 * Positivo = afasta (empurra), negativo = aproxima (puxa).
 * Pura: retorna nova distância.
 */
export function deslocar(distancia: number, delta: number): number {
  return clamp(distancia + delta);
}

/**
 * Avança em direção ao oponente (reduz distância). Respeita ARENA_MIN.
 * Ex: `avancar(5, 3)` → 2.
 */
export function avancar(distancia: number, casas: number): number {
  return deslocar(distancia, -Math.abs(casas));
}

/**
 * Recua do oponente (aumenta distância). Respeita ARENA_MAX.
 * Ex: `recuar(5, 3)` → 8.
 */
export function recuar(distancia: number, casas: number): number {
  return deslocar(distancia, Math.abs(casas));
}

/**
 * Empurra o alvo (aumenta distância entre os dois). Alias semântico de
 * `recuar` para uso em skills do tipo "Azul empurra 6 casas".
 * `casas` pode ser negativo — nesse caso vira `puxar`.
 */
export function empurrar(distancia: number, casas: number): number {
  return deslocar(distancia, casas);
}

/**
 * Puxa o alvo (diminui distância). Alias semântico de `empurrar` com
 * sinal invertido. `casas` pode ser negativo — vira `empurrar`.
 */
export function puxar(distancia: number, casas: number): number {
  return deslocar(distancia, -casas);
}

// ============================================================
// Distância entre dois pontos
// ============================================================

/**
 * Distância (em casas) entre duas posições absolutas. Ambas devem estar
 * em [ARENA_MIN, ARENA_MAX]. Útil se um dia duelistas tiverem posições
 * independentes em vez de só uma distância relativa.
 */
export function distanciaEntre(pos_a: number, pos_b: number): number {
  return Math.abs(pos_a - pos_b);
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