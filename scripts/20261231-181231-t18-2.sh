#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'buildArteMarcialDeck' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="import { getTodasFichas, validarTudo, getShikigamisSeed } from './data/loader';"
b1=a1+"\nimport { buildArteMarcialDeck } from './engine/deckBuilder';"
a2="() => (fichas.length >= 2 ? inicializarPartida({ id_partida: 'local', ficha_p1: fichas[0], ficha_p2: fichas[1] }) : null),"
b2="() => (fichas.length >= 2 ? inicializarPartida({ id_partida: 'local', ficha_p1: fichas[0], ficha_p2: fichas[1], deck_p1: buildArteMarcialDeck(), deck_p2: buildArteMarcialDeck() }) : null),"
if a1 not in s or a2 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
