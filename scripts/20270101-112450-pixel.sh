#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/TabuleiroHex.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'alcance' in s: print('SKIP: ja aplicado'); sys.exit(0)
s=s.replace("import { hexToPixel, hexRing, hexKey, type Hex } from '../engine/hexGrid';",
            "import { hexToPixel, hexRing, hexKey, hexDistance, type Hex } from '../engine/hexGrid';",1)
s=s.replace("destaque?: string[]; onHex?: (h: Hex) => void;",
            "destaque?: string[]; alcance?: number; onHex?: (h: Hex) => void;",1)
s=s.replace("destaque = [], onHex }", "destaque = [], alcance = 0, onHex }",1)
s=s.replace("fill={destaque.includes(key) ? '#2e7d32' : '#1b1b1b'}",
            "fill={destaque.includes(key) ? '#2e7d32' : (p1 && hexDistance(h, p1) <= alcance) || (p2 && hexDistance(h, p2) <= alcance) ? '#173a2a' : '#1b1b1b'}",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
