#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
pairs=[
(r'''import{ReguaDistancia}from'./ReguaDistancia';''', r'''import{ReguaDistancia}from'./ReguaDistancia';
import{avancar,recuar}from'../engine/posicionamento';'''),
(r'''<ReguaDistancia distancia={partida.distancia??1} disabled={encerrada} label_atacante={ativo.ficha.name} label_alvo={oponente.ficha.name}/>''', r'''<ReguaDistancia distancia={partida.distancia??1} disabled={encerrada} label_atacante={ativo.ficha.name} label_alvo={oponente.ficha.name} onAvancar={()=>setPartida(p=>({...p,distancia:avancar(p.distancia??1,1)}))} onRecuar={()=>setPartida(p=>({...p,distancia:recuar(p.distancia??1,1)}))}/>''')]
for old,new in pairs:
    if new in s: continue
    if old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
    s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY