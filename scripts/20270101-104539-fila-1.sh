#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'T180' in s: print('SKIP: ja aplicado'); sys.exit(0)
s=s.replace('<option value="1v1">1v1 Local</option>','',1)
s=s.replace("useState('1v1' as '1v1' | 'cpu')","useState('cpu' as '1v1' | 'cpu')",1)
s=s.replace("const [modoJogo, setModoJogo] = useState('cpu' as '1v1' | 'cpu');","const [modoJogo, setModoJogo] = useState('cpu' as '1v1' | 'cpu'); // T180",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY