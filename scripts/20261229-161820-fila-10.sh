#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'const deps = useMemo(' not in s:
    i=s.find('const fichaSelecionada =')
    if i<0: print('ERRO: ancora fichaSelecionada nao encontrada'); sys.exit(1)
    ls=s.rfind('\n',0,i)+1
    s=s[:ls]+'const deps = useMemo(() => ({ resolverAcao }), []);\n\n'+s[ls:]
if 'deps={{ resolverAcao }}' in s:
    s=s.replace('deps={{ resolverAcao }}','deps={deps}',1)
elif 'deps={deps}' not in s:
    print('ERRO: prop deps nao encontrada'); sys.exit(1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY