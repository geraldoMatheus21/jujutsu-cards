#!/usr/bin/env bash
set -euo pipefail
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''import{executarAcaoTatico,executarInicioTurnoTatico,executarFimTurnoTatico,type PartidaTatica,type IntegradorDeps}from'../engine/integradorTatico';'''
new=r'''import{executarAcaoTatico,executarTurnoTatico,type PartidaTatica,type IntegradorDeps}from'../engine/integradorTatico';'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY