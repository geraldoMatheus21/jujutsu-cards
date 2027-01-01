#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'CPU pega um deck' in s: print('SKIP: ja aplicado'); sys.exit(0)
old=r'''{partidaInicial && !started && (<div style={{padding:16,border:'1px solid #333',borderRadius:8,marginBottom:8}}><h3>Escolha o deck</h3><select value={deckId} onChange={(e)=>setDeckId(e.target.value)}><option value="arte-marcial">Arte Marcial (16)</option></select> <button type="button" onClick={()=>setStarted(true)}>Começar Partida</button></div>)}'''
new=r'''{partidaInicial && !started && (<div style={{padding:16,border:'1px solid #333',borderRadius:8,marginBottom:8}}><h3>Escolha o deck</h3><select value={deckId} onChange={(e)=>setDeckId(e.target.value)}>{decksDisponiveis().map(d=><option key={d.id} value={d.id}>{d.nome}</option>)}</select> <span>CPU pega um deck aleatório diferente.</span> <select value={modoJogo} onChange={(e)=>setModoJogo(e.target.value as '1v1'|'cpu')}><option value="1v1">1v1 Local</option><option value="cpu">Contra CPU</option></select> <button type="button" onClick={()=>setStarted(true)}>Começar Partida</button></div>)}'''
if old not in s: print('ERRO: bloco do deck nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
a="partida_inicial={partidaInicial}"
b="partida_inicial={partidaInicial}\n              modo_inicial={modoJogo}"
if a in s: s=s.replace(a,b,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY