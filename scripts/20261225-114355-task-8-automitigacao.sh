#!/usr/bin/env bash
# task-8-write.sh — cria src/engine/mitigacao.ts
set -euo pipefail

echo "==> task-8-write: engine/mitigacao.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/mitigacao.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Motor de mitigação de dano — Jujutsu Cards.
 *
 * Fórmula base: dano_final = dano_bruto * (10 / (10 + def_atual))
 * `def_atual` já inclui o multiplicador do switch EA (grau) quando ligado.
 * Camadas adicionais (bloqueio, escudo de técnica) são aplicadas após a
 * mitigação base, sem criar atributo novo na ficha.
 */

import rulesGlobal from '../../data/config/rules-global.json';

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