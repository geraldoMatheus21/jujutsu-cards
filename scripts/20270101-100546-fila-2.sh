#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/PainelJogador.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'estado_foguinho' in s.split('linear-gradient')[0] or "estado_foguinho === 'ON' ?" in s: print('SKIP: ja aplicado'); sys.exit(0)
old=r'''background: `linear-gradient(90deg, ${C.cyan}, ${C.roxo})`,'''
new=r'''background: jogador.estado_foguinho === 'ON' ? `linear-gradient(90deg, ${C.cyan}, ${C.roxo})` : '#3a3a3a','''
if old not in s: print('ERRO: fill da EA nao encontrado'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY