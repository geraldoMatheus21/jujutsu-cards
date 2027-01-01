#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if "from './skillsEspeciais'" in s: print('SKIP: ja aplicado'); sys.exit(0)
a="import { modificadoresAgregados, estadoCondicaoVazio } from './condicao';"
if a not in s: print('ERRO: import condicao nao encontrado'); sys.exit(1)
s=s.replace(a, a+"\nimport { specSkill } from './skillsEspeciais';",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY