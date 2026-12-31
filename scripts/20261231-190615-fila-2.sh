#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'modificador_acerto_global' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="rolarAcerto(1.0, nivel, rng)"
b1="rolarAcerto(1.0 + (modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_acerto_global ?? 0), nivel, rng)"
a2="tecnica.modificador_acerto,"
b2="tecnica.modificador_acerto + (modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio())).modificador_acerto_global ?? 0),"
if a1 not in s or a2 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY