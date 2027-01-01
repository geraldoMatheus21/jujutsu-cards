#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'mapaHex?' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="<ReguaDistancia distancia={partida.distancia??1} disabled={encerrada} label_atacante={ativo.ficha.name} label_alvo={oponente.ficha.name} onAvancar={()=>setPartida(p=>({...p,distancia:avancar(p.distancia??1,1)}))} onRecuar={()=>setPartida(p=>({...p,distancia:recuar(p.distancia??1,1)}))}/>"
new="<button type=\"button\" style={act} onClick={()=>setMapaHex(v=>!v)}>{mapaHex?'Régua':'Hex'}</button>\n{mapaHex?(<TabuleiroHex raio={5} p1={partida.posicao_hex?.p1} p2={partida.posicao_hex?.p2}/>):(<ReguaDistancia distancia={partida.distancia??1} disabled={encerrada} label_atacante={ativo.ficha.name} label_alvo={oponente.ficha.name} onAvancar={()=>setPartida(p=>({...p,distancia:avancar(p.distancia??1,1)}))} onRecuar={()=>setPartida(p=>({...p,distancia:recuar(p.distancia??1,1)}))}/>)}"
if old not in s: print('ERRO: linha ReguaDistancia nao encontrada'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY