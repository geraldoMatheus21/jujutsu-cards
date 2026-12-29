#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
a="import{listarReacoesValidas,type CartaReacao,type ContextoReacao,type GatilhoReacao}from'../engine/reacao';"
b="import{listarReacoesValidas,aplicarReacao,type CartaReacao,type ContextoReacao,type GatilhoReacao}from'../engine/reacao';\nimport{cartasReacaoDoRules}from'../engine/reacaoRules';"
if 'cartasReacaoDoRules' in s: print('SKIP: ja aplicado'); sys.exit(0)
if a not in s: print('ERRO: import nao encontrado'); sys.exit(1)
s=s.replace(a,b,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY