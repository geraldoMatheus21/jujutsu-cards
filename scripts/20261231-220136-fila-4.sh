#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/hexGrid.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'hexFromPixel' in s: print('SKIP: ja aplicado'); sys.exit(0)
s += '''
export function hexFromPixel(x: number, y: number, size: number): Hex {
  const q = (Math.sqrt(3) / 3 * x - y / 3) / size;
  const r = (2 / 3 * y) / size;
  return cubeRound(q, -q - r, r);
}
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY