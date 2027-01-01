#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
i=s.find('decksDisponiveis')
if i<0: print('ERRO: decksDisponiveis nao encontrado'); sys.exit(1)
head, tail = s[:i], s[i:]
head=re.sub(r"</>(\s*)\)\)(\s*:\s*\()", r"</>\1)\2", head, count=1)
tail=re.sub(r"</>(\s*)\)(\s*:\s*\()", r"</>\1))\2", tail, count=1)
s=head+tail
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
