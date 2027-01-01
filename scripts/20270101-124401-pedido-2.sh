#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/App.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if "value=\"\">-- escolha" in s: print('SKIP: ja aplicado'); sys.exit(0)
s=s.replace("useState('arte-marcial')","useState('')",1)
a='{decksDisponiveis().map(d=><option key={d.id} value={d.id}>{d.nome}</option>)}'
b='<option value="">-- escolha --</option>{decksDisponiveis().map(d=><option key={d.id} value={d.id}>{d.nome}</option>)}'
if a not in s: print('ERRO: select de decks nao encontrado'); sys.exit(1)
s=s.replace(a,b,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
