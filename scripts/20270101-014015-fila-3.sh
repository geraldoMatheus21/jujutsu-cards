#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'sortearDeck(deckId)' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="() => (fichas.length >= 2 ? inicializarPartida({ id_partida: 'local', ficha_p1: fichas[0], ficha_p2: fichas[1], deck_p1: buildArteMarcialDeck(), deck_p2: buildArteMarcialDeck() }) : null),\n    [fichas]"
new="() => (fichas.length >= 2 ? (() => { const ds = decksDisponiveis(); const p1 = ds.find((d) => d.id === deckId) ?? sortearDeck(); const p2 = sortearDeck(deckId); return inicializarPartida({ id_partida: 'local', ficha_p1: fichas[0], ficha_p2: fichas[1], deck_p1: p1.cartas, deck_p2: p2.cartas }); })() : null),\n    [fichas, deckId]"
if old not in s: print('ERRO: memo partidaInicial nao encontrado'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY