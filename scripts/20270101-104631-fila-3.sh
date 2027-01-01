#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'onHex=' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="nomeP1={partida.jogadores.p1.ficha.name} nomeP2={partida.jogadores.p2.ficha.name}/>"
b="nomeP1={partida.jogadores.p1.ficha.name} nomeP2={partida.jogadores.p2.ficha.name} onHex={(h)=>{if(vezCpu||encerrada)return;setPartida(pr=>({...pr,posicao_hex:{...(pr.posicao_hex??{p1:{q:0,r:0},p2:{q:3,r:0}}),[pr.jogador_ativo]:h}}))}}/>"
if a not in s: print('ERRO: TabuleiroHex tag nao encontrada'); sys.exit(1)
s=s.replace(a,b,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY