#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/data/config/hex-grid.json" <<'PY'
import sys,os,json
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
json.dump({'raio':5,'orientacao':'pointy-top','hex_size':28,'legenda':'T123 — config do tabuleiro hexagonal'}, open(p,'w'), indent=2)
print('OK:',p)
PY