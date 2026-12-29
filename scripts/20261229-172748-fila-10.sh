#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old="onAtivar={c=>onReacaoDecidida?.(c)} onDeixarPassar={()=>onReacaoDecidida?.(null)}"
new="onAtivar={c=>decidir(c)} onDeixarPassar={()=>decidir(null)}"
if new in s: print('SKIP: ja aplicado'); sys.exit(0)
if old not in s: print('ERRO: trecho do ModalReacao nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY