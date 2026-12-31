#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'fimFechado' in s: print('SKIP: ja aplicado'); sys.exit(0)
a0="const[agiu,setAgiu]=useState(false);"
b0=a0+"\nconst[fimFechado,setFimFechado]=useState(false);"
a1="aberto={encerrada} partida={partida}"
b1="aberto={encerrada&&!fimFechado} partida={partida}"
a2="onReiniciar={()=>{setPartida(np(partida_inicial));setAcoes([]);setUltimo(null)}}/>"
b2="onReiniciar={()=>{setPartida(np(partida_inicial));setAcoes([]);setUltimo(null)}} onFechar={()=>setFimFechado(true)}/>"
if a0 not in s or a1 not in s or a2 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a0,b0,1).replace(a1,b1,1).replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY