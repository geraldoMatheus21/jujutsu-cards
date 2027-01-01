#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'Escolha o deck' in s: print('SKIP: ja aplicado'); sys.exit(0)
m=re.search(r"\{partidaInicial \? \(\s*\n\s*<>", s)
if not m: print('ERRO: bloco partidaInicial/fragmento nao encontrado'); sys.exit(1)
deck=("!started ? (<div style={{padding:16,border:'1px solid #333',borderRadius:8,marginBottom:8}}>"
      "<h3>Escolha o deck</h3>"
      "<select value={deckId} onChange={(e)=>setDeckId(e.target.value)}>"
      "<option value=\"arte-marcial\">Arte Marcial (16)</option></select> "
      "<button type=\"button\" onClick={()=>setStarted(true)}>Começar Partida</button></div>) : (")
s=s[:m.start()]+"{partidaInicial ? ("+deck+"\n              <>"+s[m.end():]
n=re.search(r"</>(\s*)\)(\s*:\s*\()", s)
if not n: print('ERRO: fechamento do fragmento nao encontrado'); sys.exit(1)
s=s[:n.start()]+"</>"+n.group(1)+"))"+n.group(2)+s[n.end():]
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY