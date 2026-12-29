#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'const ativarC=' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="const cartasDef=useMemo(()=>cartas_reacao_defensor.length?cartas_reacao_defensor:cartasReacaoDoRules(),[cartas_reacao_defensor]);"
a2="const rA=()=>{if(!cursor||!replay_payload)return;setCursor(avancarTurno(cursor,replay_payload))};"
if a1 not in s or a2 not in s: print('ERRO: ancora nao encontrada'); sys.exit(1)
s=s.replace(a1, a1+"\nconst condCards=useMemo(()=>cartasCondicaoDoRules(),[]);", 1)
code=r'''const ativarC=(cid:string)=>{const cc=condCards.find(c=>c.id===cid);if(!cc)return;setPartida(prev=>{const r=ativarCondicao(prev.condicao??estadoCondicaoVazio(),cc,prev.jogador_ativo);if(!r.ok)return prev;const le:LogEntry={turno:prev.turno_atual,fase:prev.fase_atual,tipo:'status',mensagem:`Condição ativada: ${cc.nome}`,autor:prev.jogador_ativo};return{...prev,condicao:r.estado,log_combate:[...prev.log_combate,le]}})};'''
s=s.replace(a2, code+"\n"+a2, 1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY