#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''<button key={c.id} type="button" style={act} onClick={()=>uc(c.id)}>{c.id}</button>'''
new=r'''<button key={c.id} type="button" style={act} onClick={()=>uc(c.id)} disabled={vezCpu}>{c.id}</button>'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY