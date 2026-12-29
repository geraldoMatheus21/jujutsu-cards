#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/reacao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'contra_pct' in s: print('SKIP: ja aplicado'); sys.exit(0)
a='reducao_fixa?:number;contra_dano?:number;deixa_passar_dano?:boolean'
b='reducao_fixa?:number;contra_dano?:number;contra_pct?:number;deixa_passar_dano?:boolean'
c='ct=Math.max(0,c.contra_dano??0)'
d='ct=Math.max(0,c.contra_pct?c.contra_pct*b:(c.contra_dano??0))'
if a not in s or c not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a,b,1).replace(c,d,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY

