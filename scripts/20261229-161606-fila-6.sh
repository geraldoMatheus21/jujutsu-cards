#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''<FeedbackRecurso deltas={deltas} limite={8} nivel_barreira={nb(ativo)} titulo="Últimos deltas"/>'''
new=r'''<FeedbackRecurso deltas={deltas} limite={8} nivel_barreira={nb(ativo)} titulo="Últimos deltas"/>
<div style={{maxHeight:120,overflowY:'auto',border:'1px solid #333',padding:6,borderRadius:4,background:'#111',fontSize:10}}>{partida.log_combate.slice(-12).map((l,i)=><div key={`${l.turno}-${i}`} style={{marginBottom:2}}><span style={{color:'#666'}}>T{l.turno} [{l.fase}]</span> <span style={{color:'#888'}}>{l.tipo}</span> {l.mensagem}</div>)}</div>'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY