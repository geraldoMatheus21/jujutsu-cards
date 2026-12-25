#!/usr/bin/env bash
# task-26-write.sh — atualiza src/engine/mitigacao.ts
# +mitigarComSwitch (pipeline: switch EA -> barreira -> armadura LoL)
# aplicarMitigacao mantida intacta para compatibilidade
set -euo pipefail

echo "==> task-26-write: engine/mitigacao.ts (+mitigarComSwitch)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/mitigacao.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Motor de mitigação de dano — Jujutsu Cards.
 *
 * Duas entradas:
 *
 *   1) aplicarMitigacao(input) — versão base (task 8), intacta.
 *      Pipeline: dano_bruto -> LoL com def_atual -> bloqueio % -> escudo absoluto.
 *
 *   2) mitigarComSwitch(input) — versão completa (task 26).
 *      Pipeline: dano_bruto -> switch EA (def_atual dinâmico) -> barreira (absorve)
 *      -> armadura (LoL com def_atual) -> dano final em PV.
 *
 * Fórmula LoL (ambas): dano_final = dano_bruto * (10 / (10 + def_atual))
 */

import rulesGlobal from '../../data/config/rules-global.json';
import { Barreira, aplicarDano as aplicarDanoNaBarreira } from './barreiraEncomendada';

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

export interface MitigarComSwitchInput {
  dano_bruto: number;
  def_base: number;
  grau: Grau;
  switch_on: boolean;
  /** Barreira opcional — se presente e ativa, absorve dano antes da armadura. */
  barreira?: Barreira | null;
}

export interface MitigarComSwitchResult {
  dano_bruto: number;
  def_atual: number;
  multiplicador_switch: number;
  /** Dano que chega na armadura (após absorção da barreira). */
  dano_apos_barreira: number;
  /** Barreira resultante (nova instância; pode ter quebrado). null se não havia barreira. */
  barreira_resultante: Barreira | null;
  /** Dano final que vai pros PVs. */
  dano_final: number;
  barreira_quebrada: boolean;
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

/**
 * Mitigação completa com switch EA defensivo + barreira + armadura (task 26).
 *
 * Pipeline:
 *   1. def_atual = def_base * switch_ea_mult[grau] (se switch ON; senão def_base)
 *   2. Se barreira ativa: barreira absorve (fórmula própria, ver barreiraEncomendada.ts)
 *      → dano_excedente passa; barreira quebrada = true se hp_atual <= 0
 *   3. Armadura (LoL): dano_final = dano_restante * (10 / (10 + def_atual))
 *
 * Se não houver barreira (null/undefined/inativa), passo 2 é no-op.
 */
export function mitigarComSwitch(input: MitigarComSwitchInput): MitigarComSwitchResult {
  const { dano_bruto, def_base, grau, switch_on, barreira = null } = input;

  const mult = switch_on ? multiplicadorSwitch(grau) : 1;
  const d_atual = def_base * mult;

  let dano_restante = dano_bruto;
  let barreira_resultante: Barreira | null = barreira;
  let barreira_quebrada = false;

  if (barreira && barreira.ativa && dano_bruto > 0) {
    const dano_barreira = aplicarDanoNaBarreira(barreira, dano_bruto);
    barreira_resultante = dano_barreira.barreira;
    barreira_quebrada = dano_barreira.quebrada;
    dano_restante = dano_barreira.dano_excedente;
  }

  const dano_final = dano_restante * (10 / (10 + d_atual));

  return {
    dano_bruto,
    def_atual: d_atual,
    multiplicador_switch: mult,
    dano_apos_barreira: dano_restante,
    barreira_resultante,
    dano_final,
    barreira_quebrada,
  };
}
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "AVISO: atualizando $FILE (diff abaixo; git preserva versão anterior)" >&2
  diff -u "$FILE" "$TMP" >&2 || true
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE atualizado"