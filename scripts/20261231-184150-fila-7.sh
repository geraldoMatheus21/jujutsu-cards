#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'Math.max(0, atacante.ea_atual - custo)' in s: print('SKIP: ja aplicado'); sys.exit(0)
if 'atacante.ea_atual - custo,' not in s: print('ERRO: debito de EA nao encontrado'); sys.exit(1)
s=s.replace('atacante.ea_atual - custo,','Math.max(0, atacante.ea_atual - custo),')
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY