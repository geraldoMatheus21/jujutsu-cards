#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/partida.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'Math.floor(Math.random()*3)' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="posicao_hex: { p1: { q: 0, r: 0 }, p2: { q: 3, r: 0 } },"
new="posicao_hex: { p1: { q: Math.floor(Math.random()*3), r: 0 }, p2: { q: 3 + Math.floor(Math.random()*3), r: 0 } },"
if old not in s: print('ERRO: posicao_hex inicial nao encontrado'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY