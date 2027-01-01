#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'decksDisponiveis().map' in s: print('SKIP: ja aplicado'); sys.exit(0)
if 'deckOptions' not in s:
    a="import { buildArteMarcialDeck } from './engine/deckBuilder';"
    if a not in s: print('ERRO: import deckBuilder nao encontrado'); sys.exit(1)
    s=s.replace(a, a+"\nimport { decksDisponiveis, sortearDeck } from './engine/deckOptions';", 1)
if 'modoJogo' not in s:
    a="const [deckId, setDeckId] = useState('arte-marcial');"
    if a not in s: print('ERRO: estado deckId nao encontrado'); sys.exit(1)
    s=s.replace(a, a+"\n  const [modoJogo, setModoJogo] = useState('1v1' as '1v1' | 'cpu');", 1)
a1='<option value="arte-marcial">Arte Marcial (16)</option>'
if a1 in s:
    s=s.replace(a1, '{decksDisponiveis().map(d=><option key={d.id} value={d.id}>{d.nome}</option>)}', 1)
a2=r'''<button type="button" onClick={()=>setStarted(true)}>Começar Partida</button>'''
if a2 in s:
    b2=r'''<select value={modoJogo} onChange={(e)=>setModoJogo(e.target.value as '1v1'|'cpu')}><option value="1v1">1v1 Local</option><option value="cpu">Contra CPU</option></select> '''+a2
    s=s.replace(a2, b2, 1)
if 'modo_inicial={modoJogo}' not in s:
    a3='partida_inicial={partidaInicial}'
    if a3 in s: s=s.replace(a3, a3+'\n              modo_inicial={modoJogo}', 1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY