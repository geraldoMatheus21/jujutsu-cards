#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'nomeP1' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="p2={partida.posicao_hex?.p2}"
b="p2={partida.posicao_hex?.p2} nomeP1={partida.jogadores.p1.ficha.name} nomeP2={partida.jogadores.p2.ficha.name}"
if a not in s: print('ERRO: TabuleiroHex props nao encontrados'); sys.exit(1)
s=s.replace(a,b,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY