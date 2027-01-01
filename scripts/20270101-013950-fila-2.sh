#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'deckOptions' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="import { buildArteMarcialDeck } from './engine/deckBuilder';"
b1=a1+"\nimport { decksDisponiveis, sortearDeck } from './engine/deckOptions';"
a2="const [deckId, setDeckId] = useState('arte-marcial');"
b2=a2+"\n  const [modoJogo, setModoJogo] = useState<'1v1' | 'cpu'>('1v1');"
if a1 not in s or a2 not in s: print('ERRO: import/estado deckId nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY