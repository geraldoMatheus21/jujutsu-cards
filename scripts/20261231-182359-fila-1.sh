#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'setAcoes' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="import type{ReplayPayload}from'../engine/replayExport';"
b1="import type{ReplayPayload,AcaoRegistrada}from'../engine/replayExport';"
a2="const[modo,setModo]=useState<ModoJogo>(modo_inicial);"
b2=a2+"\nconst[acoes,setAcoes]=useState<AcaoRegistrada[]>([]);"
a3="const r=executarTurnoTatico(deps,partida,i,seeds,rng);"
b3=a3+"setAcoes(a=>[...a,{turno:partida.turno_atual,fase:partida.fase_atual,autor:partida.jogador_ativo,intencao:i,ok:!!(r.resultado_acao&&r.resultado_acao.ok),motivo:r.resultado_acao?.motivo}]);"
a4="aberto={encerrada} partida={partida} config="
b4="aberto={encerrada} partida={partida} acoes={acoes} config="
if a1 not in s or a2 not in s or a3 not in s or a4 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1).replace(a3,b3,1).replace(a4,b4,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY