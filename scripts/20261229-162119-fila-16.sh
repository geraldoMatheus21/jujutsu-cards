#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
pairs=[
(r'''import{FeedbackRecurso,bordaBarreira,type FeedbackDelta,type NivelBarreira}from'./FeedbackRecurso';''', r'''import{FeedbackRecurso,bordaBarreira,type FeedbackDelta,type NivelBarreira}from'./FeedbackRecurso';
import{toggleSwitch,type Personagem}from'../engine/switchEa';'''),
(r'''const botJ=()=>{if(partida.encerrada||partida.jogador_ativo!=='p2')return;const r=executarTurnoBotComFallback(partida,'p2',seeds,botDeps,rng);setPartida(r.partida)};''', r'''const botJ=()=>{if(partida.encerrada||partida.jogador_ativo!=='p2')return;const r=executarTurnoBotComFallback(partida,'p2',seeds,botDeps,rng);setPartida(r.partida)};
const sw=(jid:IdJogador)=>{setPartida(p=>{const j=p.jogadores[jid];const r=toggleSwitch(j.ficha as unknown as Personagem,j.estado_foguinho);return{...p,jogadores:{...p.jogadores,[jid]:{...j,estado_foguinho:r.estado,stats_efetivos:r.stats_efetivos as unknown as JogadorEstado['stats_efetivos'],custo_ea_mult:r.custo_ea_mult}}}})};''')]
for old,new in pairs:
    if new in s: continue
    if old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
    s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY