#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R" <<'PY'
import sys,os
p=os.path.join(sys.argv[1],'src/components/ArenaCombate.tsx')
if not os.path.exists(p): print('SKIP: ja removido'); sys.exit(0)
os.remove(p); print('OK: removido',p)
PY