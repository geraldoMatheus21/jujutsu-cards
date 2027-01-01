#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'alcance={2}' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="nomeP2={partida.jogadores.p2.ficha.name}"
if a not in s: print('ERRO: TabuleiroHex props nao encontrado'); sys.exit(1)
s=s.replace(a, "nomeP2={partida.jogadores.p2.ficha.name} alcance={2}",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
