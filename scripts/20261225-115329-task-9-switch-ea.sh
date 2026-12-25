#!/usr/bin/env bash
# task-9-write.sh — cria src/engine/switchEa.ts
set -euo pipefail

echo "==> task-9-write: engine/switchEa.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/switchEa.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Estado do 11_estado_ea_switch (foguinho) — Jujutsu Cards.
 *
 * ON  → aplica multiplicador do grau sobre pv/ea/def/atk base.
 *       Se o personagem tem a skill "mugen" (Gojo), liga o Mugen
 *       automaticamente (escudo em camadas + −40% de custo de EA).
 * OFF → retorna aos valores base, mugen desligado.
 *
 * Não toca em nivel_barreira nem em UI/cor — isso é responsabilidade
 * das camadas de render.
 */

import rulesGlobal from '../../data/config/rules-global.json';
import { Grau, multiplicadorSwitch } from './mitigacao';

export type SwitchEstado = 'ON' | 'OFF';

export interface Personagem {
  id: string;
  name: string;
  schema_slots: {
    '1_grau': Grau;
    '3_pv_base': number;
    '4_ea_base': number;
    '5_def_base': number;
    '6_atk_base': number;
    '11_estado_ea_switch': {
      ui_control: string;
      default_state: SwitchEstado;
      targets: string[];
    };
  };
  nivel_barreira: number;
  skills: Array<{ id: string; [key: string]: unknown }>;
}

export interface StatsEfetivos {
  pv_base: number;
  ea_base: number;
  def_base: number;
  atk_base: number;
}

export interface SwitchResult {
  estado: SwitchEstado;
  multiplicador: number;
  stats_base: StatsEfetivos;
  stats_efetivos: StatsEfetivos;
  mugen_ativo: boolean;
  /** Multiplicador de custo de EA: 0.60 quando Mugen ativo, 1.0 caso contrário. */
  custo_ea_mult: number;
}

function temMugen(personagem: Personagem): boolean {
  return personagem.skills?.some((s) => s.id === 'mugen') ?? false;
}

function reducaoMugen(): number {
  const r = (rulesGlobal as any).formulas?.mugen?.reducao_custo_global;
  return typeof r === 'number' ? r : 0.4;
}

export function aplicarSwitch(personagem: Personagem, estado: SwitchEstado): SwitchResult {
  const s = personagem.schema_slots;
  const base: StatsEfetivos = {
    pv_base: s['3_pv_base'],
    ea_base: s['4_ea_base'],
    def_base: s['5_def_base'],
    atk_base: s['6_atk_base'],
  };

  if (estado === 'OFF') {
    return {
      estado: 'OFF',
      multiplicador: 1,
      stats_base: base,
      stats_efetivos: { ...base },
      mugen_ativo: false,
      custo_ea_mult: 1,
    };
  }

  const mult = multiplicadorSwitch(s['1_grau']);
  const efetivos: StatsEfetivos = {
    pv_base: base.pv_base * mult,
    ea_base: base.ea_base * mult,
    def_base: base.def_base * mult,
    atk_base: base.atk_base * mult,
  };

  const mugen_ativo = temMugen(personagem);
  const custo_ea_mult = mugen_ativo ? 1 - reducaoMugen() : 1;

  return {
    estado: 'ON',
    multiplicador: mult,
    stats_base: base,
    stats_efetivos: efetivos,
    mugen_ativo,
    custo_ea_mult,
  };
}

export function toggleSwitch(personagem: Personagem, estadoAtual: SwitchEstado): SwitchResult {
  return aplicarSwitch(personagem, estadoAtual === 'ON' ? 'OFF' : 'ON');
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