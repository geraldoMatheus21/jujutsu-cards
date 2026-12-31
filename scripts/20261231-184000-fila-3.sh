#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'setAgiu' in s: print('SKIP: ja aplicado'); sys.exit(0)
a0="const[acoes,setAcoes]=useState<AcaoRegistrada[]>([]);"
b0=a0+"\nconst[agiu,setAgiu]=useState(false);"
a1="const r=executarTurnoTatico(deps,partida,i,seeds,rng);setAcoes"
b1="const r=executarTurnoTatico(deps,partida,i,seeds,rng);setAgiu(true);setAcoes"
a2="const prox=()=>{if(partida.encerrada)return;const na=opDe(partida.jogador_ativo);setPartida({...partida,jogador_ativo:na,oponente:opDe(na),turno_atual:partida.turno_atual+1});setUltimo(null)};"
b2="const prox=()=>{if(partida.encerrada)return;if(!agiu)return;const na=opDe(partida.jogador_ativo);setPartida({...partida,jogador_ativo:na,oponente:opDe(na),turno_atual:partida.turno_atual+1});setUltimo(null);setAgiu(false)};"
a3="const botJ=()=>{if(partida.encerrada||partida.jogador_ativo!=='p2')return;const r=executarTurnoBotComFallback(partida,'p2',seeds,botDeps,rng);setPartida(r.partida)};"
b3="const botJ=()=>{if(partida.encerrada||partida.jogador_ativo!=='p2')return;const r=executarTurnoBotComFallback(partida,'p2',seeds,botDeps,rng);setPartida(r.partida);setAgiu(true)};"
if a0 not in s or a1 not in s or a2 not in s or a3 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a0,b0,1).replace(a1,b1,1).replace(a2,b2,1).replace(a3,b3,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY