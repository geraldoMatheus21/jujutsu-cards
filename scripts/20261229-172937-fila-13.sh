#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
a="import{estadoCondicaoVazio}from'../engine/condicao';"
b="import{estadoCondicaoVazio,ativar as ativarCondicao,modificadoresAgregados}from'../engine/condicao';\nimport{cartasCondicaoDoRules}from'../engine/condicaoRules';"
if 'cartasCondicaoDoRules' in s: print('SKIP: ja aplicado'); sys.exit(0)
if a not in s: print('ERRO: import condicao nao encontrado'); sys.exit(1)
s=s.replace(a,b,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY