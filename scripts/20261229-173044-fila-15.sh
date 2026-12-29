#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if '>Condições:<' in s: print('SKIP: ja aplicado'); sys.exit(0)
old=r'''<div style={{fontSize:11,color:'#888',marginBottom:4}}>Cartas na mão ({ativo.cartas_mao.length}):</div>'''
new=r'''<div style={{fontSize:11,color:'#888',marginBottom:4}}>Condições:</div><div style={{display:'flex',flexWrap:'wrap',gap:6,marginBottom:8}}>{condCards.map(c=><button key={c.id} type="button" style={act} onClick={()=>ativarC(c.id)}>{c.nome}</button>)}</div>
<div style={{fontSize:11,color:'#888',marginBottom:4}}>Cartas na mão ({ativo.cartas_mao.length}):</div>'''
if old not in s: print('ERRO: trecho Cartas na mao nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY