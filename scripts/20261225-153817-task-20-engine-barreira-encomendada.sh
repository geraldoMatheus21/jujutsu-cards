#!/usr/bin/env bash
# task-20-write.sh — cria src/engine/barreiraEncomendada.ts
set -euo pipefail

echo "==> task-20-write: engine/barreiraEncomendada.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/barreiraEncomendada.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Barreira Encomendada — Jujutsu Cards.
 *
 * Regras (rules-global.barreira_encomendada + task 16):
 *   - HP        = pv_base * eficacia_mult[nivel_luta]
 *   - Resistência = nivel_ea + nivel_feiticeiro
 *       · nivel_ea        = grau de 7_manipulacao_ea (string → 1..7)
 *       · nivel_feiticeiro = grau de 1_grau (string → 1..7)
 *
 * Aplicação de dano:
 *   Usa a fórmula de mitigação LoL (mitigacao.ts, task 8):
 *     dano_efetivo = dano_bruto * (10 / (10 + resistencia))
 *   O dano efetivo consome hp_atual da barreira. Quando hp_atual
 *   chega a zero, a barreira cai e o excedente passa ao alvo
 *   (`dano_excedente`).
 *
 * Escala dos graus (mesma de rules-global.raridade):
 *   4º Grau = 1, 3º Grau = 2, 2º Grau = 3, Semi-1º Grau = 4,
 *   1º Grau = 5, Especial = 6, Especial Calamidade = 7.
 *   Aceita "1º Grau" e "Grau 1" como sinônimos (= 5).
 */

import rulesGlobal from '../../data/config/rules-global.json';

export interface PersonagemBarreira {
  id: string;
  name: string;
  schema_slots: {
    '1_grau': string;
    '3_pv_base': number;
    '4_ea_base': number;
    '7_manipulacao_ea': string;
    '12_nivel_luta': string;
    [key: string]: unknown;
  };
}

export interface Barreira {
  criada_por: string;
  hp_max: number;
  hp_atual: number;
  resistencia: number;
  ativa: boolean;
}

export interface AplicarDanoResult {
  barreira: Barreira;
  /** Dano após mitigação pela resistência da barreira. */
  dano_efetivo: number;
  /** Dano que passa ao alvo (após quebrar a barreira). */
  dano_excedente: number;
  quebrada: boolean;
}

const GRAU_PARA_NIVEL: Record<string, number> = {
  '4º Grau': 1,
  '3º Grau': 2,
  '2º Grau': 3,
  'Semi-1º Grau': 4,
  '1º Grau': 5,
  'Grau 1': 5,
  'Especial': 6,
  'Especial Calamidade': 7,
};

/** Converte grau (string) para nível 1..7. Lança se desconhecido. */
export function grauParaNivel(grau: string): number {
  const n = GRAU_PARA_NIVEL[grau];
  if (typeof n !== 'number') {
    throw new Error(`Grau desconhecido: "${grau}"`);
  }
  return n;
}

/** Lê eficacia_mult[nivel_luta] do rules-global. Lança se desconhecido. */
export function eficaciaMult(nivel_luta: string): number {
  const m = (rulesGlobal as any).nivel_luta?.eficacia_mult?.[nivel_luta];
  if (typeof m !== 'number') {
    throw new Error(`nivel_luta desconhecido: "${nivel_luta}"`);
  }
  return m;
}

/**
 * Cria uma barreira encomendada a partir do feiticeiro que a conjura.
 * HP = pv_base * eficacia_mult[nivel_luta]
 * Resistência = nivel(7_manipulacao_ea) + nivel(1_grau)
 */
export function criarBarreira(p: PersonagemBarreira): Barreira {
  const s = p.schema_slots;
  const hp_max = s['3_pv_base'] * eficaciaMult(s['12_nivel_luta']);
  const resistencia =
    grauParaNivel(s['7_manipulacao_ea']) + grauParaNivel(s['1_grau']);
  return {
    criada_por: p.id,
    hp_max,
    hp_atual: hp_max,
    resistencia,
    ativa: true,
  };
}

/**
 * Aplica dano bruto à barreira.
 * - Barreira inativa → dano_efetivo=0, dano_excedente=dano_bruto, quebrada=false.
 * - Barreira ativa → dano_efetivo = dano_bruto * (10 / (10 + resistencia)).
 *   Se hp_atual - dano_efetivo <= 0, barreira quebra; excedente passa.
 */
export function aplicarDano(barreira: Barreira, dano_bruto: number): AplicarDanoResult {
  if (!barreira.ativa) {
    return {
      barreira,
      dano_efetivo: 0,
      dano_excedente: dano_bruto,
      quebrada: false,
    };
  }
  if (dano_bruto <= 0) {
    return { barreira, dano_efetivo: 0, dano_excedente: 0, quebrada: false };
  }
  const dano_efetivo = dano_bruto * (10 / (10 + barreira.resistencia));
  const hp_restante = barreira.hp_atual - dano_efetivo;
  if (hp_restante <= 0) {
    return {
      barreira: {
        ...barreira,
        hp_atual: 0,
        ativa: false,
      },
      dano_efetivo,
      dano_excedente: Math.max(0, -hp_restante),
      quebrada: true,
    };
  }
  return {
    barreira: { ...barreira, hp_atual: hp_restante },
    dano_efetivo,
    dano_excedente: 0,
    quebrada: false,
  };
}

/** Restaura HP até hp_max. Não reativa barreira quebrada. */
export function curar(barreira: Barreira, valor: number): Barreira {
  if (!barreira.ativa) return barreira;
  const v = Math.max(0, valor);
  return { ...barreira, hp_atual: Math.min(barreira.hp_max, barreira.hp_atual + v) };
}

/** Desfaz a barreira (deixa inativa, HP zerado). Idempotente. */
export function desfazer(barreira: Barreira): Barreira {
  if (!barreira.ativa) return barreira;
  return { ...barreira, hp_atual: 0, ativa: false };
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