#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''<div style={{fontSize:11,color:'#888',marginBottom:4}}>Cartas na mão ({ativo.cartas_mao.length}):</div>'''
new=r'''{ultimo&&!ultimo.ok&&(<div style={{fontSize:11,color:'#f85149',marginBottom:6}}>⚠ {ultimo.motivo??'ação recusada'}</div>)}
<div style={{fontSize:11,color:'#888',marginBottom:4}}>Cartas na mão ({ativo.cartas_mao.length}):</div>'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY