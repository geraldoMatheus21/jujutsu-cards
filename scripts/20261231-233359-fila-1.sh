#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/types/game.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'posicao_hex' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="  distancia?: number;\n}"
new="  distancia?: number;\n  posicao_hex?: { p1: { q: number; r: number }; p2: { q: number; r: number } };\n}"
if old not in s: print('ERRO: PartidaEstado nao encontrado'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY