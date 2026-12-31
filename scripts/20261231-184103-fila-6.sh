#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if '_cme' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="  const custo = tecnica.custo_ea * atacante.custo_ea_mult;"
new="  const _cme = modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_custo_ea_global ?? 0;\n  const custo = tecnica.custo_ea * atacante.custo_ea_mult * (1 + _cme);"
if old not in s: print('ERRO: custo da tecnica nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY