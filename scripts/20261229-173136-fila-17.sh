#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'condMods' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="const condCards=useMemo(()=>cartasCondicaoDoRules(),[]);"
a2=r'''<FeedbackRecurso deltas={deltas} limite={8} nivel_barreira={nb(ativo)} titulo="Últimos deltas"/>'''
if a1 not in s or a2 not in s: print('ERRO: ancora nao encontrada'); sys.exit(1)
s=s.replace(a1, a1+"\nconst condMods=useMemo(()=>modificadoresAgregados(partida.condicao??estadoCondicaoVazio()),[partida.condicao]);", 1)
disp=r'''<div style={{fontSize:10,color:'#888',marginBottom:4}}>Condições ativas: {(partida.condicao?.ativas??[]).map(a=>`${a.nome} (${a.duracao_restante})`).join(', ')||'—'} · mods: {JSON.stringify(condMods)}</div>
'''
s=s.replace(a2, disp+a2, 1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY