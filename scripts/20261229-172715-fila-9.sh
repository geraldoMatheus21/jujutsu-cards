#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'const decidir=' in s: print('SKIP: ja aplicado'); sys.exit(0)
anchor="const rA=()=>{if(!cursor||!replay_payload)return;setCursor(avancarTurno(cursor,replay_payload))};"
if anchor not in s: print('ERRO: ancora rA nao encontrada'); sys.exit(1)
code=r'''const decidir=(c:CartaReacao|null)=>{onReacaoDecidida?.(c);const p=reacao_pendente;const dd=reacao_dano;setReacaoPendente(null);setReacaoDano(null);if(!c||!p)return;const idA=p.atacante_id;const idD=opDe(idA);const d0=partida.jogadores[idD];const ctx:ContextoReacao={gatilho:p.gatilho,dano_bruto:p.dano_bruto,ea_defensor:d0.ea_atual,ea_mult_defensor:d0.custo_ea_mult};const rr=aplicarReacao(c,ctx);setPartida(prev=>{const jd=prev.jogadores[idD];const ja=prev.jogadores[idA];const ratio=p.dano_bruto>0?rr.dano_bruto_apos/p.dano_bruto:1;const dev=dd?dd.dano_final*(1-ratio):0;const nvd={...jd,ea_atual:Math.max(0,jd.ea_atual-rr.custo_ea_gasto),pv_atual:Math.min(jd.pv_max,jd.pv_atual+dev)};const nva={...ja,pv_atual:Math.max(0,ja.pv_atual-rr.contra_dano)};const le:LogEntry={turno:prev.turno_atual,fase:prev.fase_atual,tipo:'status',mensagem:`Reação — ${rr.resumo}`,autor:idD};return{...prev,jogadores:{...prev.jogadores,[idD]:nvd,[idA]:nva},log_combate:[...prev.log_combate,le]}})};'''
s=s.replace(anchor, code+"\n"+anchor,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY