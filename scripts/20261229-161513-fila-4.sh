#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''const prox=()=>{if(partida.encerrada)return;const fim=executarFimTurnoTatico(partida);let p=fim.partida;const na=opDe(p.jogador_ativo);p={...p,jogador_ativo:na,oponente:opDe(na),turno_atual:p.turno_atual+1,log_combate:[...p.log_combate,...fim.logs]};const ini=executarInicioTurnoTatico(p,seeds);p={...ini.partida,log_combate:[...ini.partida.log_combate,...ini.logs]};setPartida(p)};'''
new=r'''const prox=()=>{if(partida.encerrada)return;const na=opDe(partida.jogador_ativo);setPartida({...partida,jogador_ativo:na,oponente:opDe(na),turno_atual:partida.turno_atual+1});setUltimo(null)};'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY