#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/hexGrid.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'hexOcupavel' in s: print('SKIP: ja aplicado'); sys.exit(0)
s += '''
export function hexOcupavel(h: Hex, ocupados: Set<string>): boolean { return !ocupados.has(hexKey(h)); }
export function primeiroLivre(livre: Hex[], ocupados: Set<string>): Hex | null { return livre.find((h) => hexOcupavel(h, ocupados)) ?? null; }
export function bonusFlanco(alvo: Hex, atacantes: Hex[]): number { const adj = atacantes.filter((a) => hexDistance(a, alvo) === 1).length; return adj >= 2 ? 1 : 0; }
export type TerrenoHex = 'normal' | 'cobertura' | 'risco';
export function modificadorTerreno(t: TerrenoHex): number { return t === 'cobertura' ? -0.2 : t === 'risco' ? 0.2 : 0; }
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY