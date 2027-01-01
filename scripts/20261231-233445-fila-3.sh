#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'TabuleiroHex' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="import{ReguaDistancia}from'./ReguaDistancia';"
b=a+"\nimport{TabuleiroHex}from'./TabuleiroHex';"
if a not in s: print('ERRO: import ReguaDistancia nao encontrado'); sys.exit(1)
s=s.replace(a,b,1)
a2="const[modo,setModo]=useState<ModoJogo>(modo_inicial);"
b2=a2+"\nconst[mapaHex,setMapaHex]=useState(false);"
if a2 not in s: print('ERRO: estado modo nao encontrado'); sys.exit(1)
s=s.replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY