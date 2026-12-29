#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
pairs=[
(r'''const encerrada=partida.encerrada;const ativo=partida.jogadores[partida.jogador_ativo];const oponente=partida.jogadores[partida.oponente];''', r'''const encerrada=partida.encerrada;const ativo=partida.jogadores[partida.jogador_ativo];const oponente=partida.jogadores[partida.oponente];
const vezCpu=modo==='cpu'&&partida.jogador_ativo==='p2';'''),
(r'''<button type="button" style={act} onClick={ab}>Ataque Básico</button>''', r'''<button type="button" style={act} onClick={ab} disabled={vezCpu}>Ataque Básico</button>'''),
(r'''<button type="button" style={act} onClick={pa}>Passar</button>''', r'''<button type="button" style={act} onClick={pa} disabled={vezCpu}>Passar</button>'''),
(r'''<button type="button" style={act} onClick={()=>exec({tipo:'ativar_pacto',alvo_id:partida.oponente})}>Ativar Pacto</button>''', r'''<button type="button" style={act} onClick={()=>exec({tipo:'ativar_pacto',alvo_id:partida.oponente})} disabled={vezCpu}>Ativar Pacto</button>'''),
(r'''<button type="button" style={act} onClick={()=>exec({tipo:'usar_barreira'})}>Ativar Barreira</button>''', r'''<button type="button" style={act} onClick={()=>exec({tipo:'usar_barreira'})} disabled={vezCpu}>Ativar Barreira</button>''')]
for old,new in pairs:
    if new in s: continue
    if old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
    s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY