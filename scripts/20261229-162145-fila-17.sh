#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''<div style={{fontSize:10,color:'#888',marginTop:4}}>foguinho: <span style={{color:j.estado_foguinho==='ON'?'#ffb300':'#666'}}>{j.estado_foguinho}</span></div>'''
new=r'''<div style={{fontSize:10,color:'#888',marginTop:4}}>foguinho: <span style={{color:j.estado_foguinho==='ON'?'#ffb300':'#666'}}>{j.estado_foguinho}</span><button type="button" onClick={()=>sw(jid)} disabled={encerrada||!ia} style={{marginLeft:6,fontSize:9,padding:'2px 6px',cursor:'pointer'}}>trocar</button></div>'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY