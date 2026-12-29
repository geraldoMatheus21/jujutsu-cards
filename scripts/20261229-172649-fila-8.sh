#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'setReacaoPendente({' in s: print('SKIP: ja aplicado'); sys.exit(0)
old=r'''setUltimo(r.resultado_acao?{ok:r.resultado_acao.ok,motivo:r.resultado_acao.motivo}:null)};'''
new=r'''setUltimo(r.resultado_acao?{ok:r.resultado_acao.ok,motivo:r.resultado_acao.motivo}:null);const dl=r.logs.find(l=>l.tipo==='dano'&&(l as any).alvo===partida.oponente);if(dl){const p0=(dl.payload??{}) as any;const db=typeof p0.dano_bruto==='number'?p0.dano_bruto:0;const df=typeof p0.dano_final==='number'?p0.dano_final:0;const gat=i.tipo==='ataque_basico'?'ao_receber_ataque_corpo_a_corpo':(i.tipo==='arte_marcial'||i.tipo==='tecnica')?'ao_sofrer_tecnica_ea':null;if(gat&&db>0){const d0=partida.jogadores[partida.oponente];const cc:ContextoReacao={gatilho:gat as GatilhoReacao,dano_bruto:db,ea_defensor:d0.ea_atual,ea_mult_defensor:d0.custo_ea_mult};if(listarReacoesValidas(cartasDef,cc).some(x=>x.pode_usar)){setReacaoPendente({gatilho:gat as GatilhoReacao,dano_bruto:db,atacante_id:partida.jogador_ativo});setReacaoDano({dano_bruto:db,dano_final:df})}}};'''
if old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY