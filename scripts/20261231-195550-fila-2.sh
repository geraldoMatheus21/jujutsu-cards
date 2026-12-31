#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/tests/hexGrid.test.ts" <<'PY'
import sys,os
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
os.makedirs(os.path.dirname(p),exist_ok=True)
open(p,'w',encoding='utf-8').write('''import { describe, it, expect } from 'vitest';
import { hexDistance, hexNeighbors, hexRing, hexLine, hexClamp } from '../src/engine/hexGrid';
describe('hexGrid', () => {
  it('distancia', () => { expect(hexDistance({q:0,r:0},{q:0,r:0})).toBe(0); expect(hexDistance({q:0,r:0},{q:1,r:0})).toBe(1); expect(hexDistance({q:0,r:0},{q:2,r:-1})).toBe(2); });
  it('vizinhos', () => { expect(hexNeighbors({q:0,r:0})).toHaveLength(6); });
  it('anel', () => { expect(hexRing({q:0,r:0},1)).toHaveLength(6); expect(hexRing({q:0,r:0},2)).toHaveLength(12); });
  it('linha', () => { expect(hexLine({q:0,r:0},{q:2,r:0})).toHaveLength(3); });
  it('clamp', () => { expect(hexDistance(hexClamp({q:9,r:0},5),{q:0,r:0})).toBeLessThanOrEqual(5); });
});
''')
print('OK:',p)
PY