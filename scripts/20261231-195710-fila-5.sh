#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/hexGrid.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'emAlcanceHex' in s: print('SKIP: ja aplicado'); sys.exit(0)
s += '''
export function emAlcanceHex(a: Hex, b: Hex, alcance: string): boolean {
  const d = hexDistance(a, b);
  if (alcance === 'corpo-a-corpo') return d <= 1;
  if (alcance === 'curta') return d <= 2;
  if (alcance === 'media') return d <= 5;
  if (alcance === 'longa') return d <= 12;
  return false;
}
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY