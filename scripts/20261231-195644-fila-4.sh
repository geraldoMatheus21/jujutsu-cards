#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/hexGrid.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'barreiraBloqueia' in s: print('SKIP: ja aplicado'); sys.exit(0)
s += '''
export function barreiraBloqueia(nivel: number): boolean { return nivel >= 3; }
export function hexLoS(a: Hex, b: Hex, bloqueados: Set<string>): boolean {
  return hexLine(a, b).every((h) => hexKey(h) === hexKey(a) || hexKey(h) === hexKey(b) || !bloqueados.has(hexKey(h)));
}
export function deslocarHex(h: Hex, dir: Hex, casas: number, radius = 5): Hex { return hexClamp({ q: h.q + dir.q * casas, r: h.r + dir.r * casas }, radius); }
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY