#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'onReiniciar' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="ficha_p2:partida.jogadores.p2.ficha}}/>"
new="ficha_p2:partida.jogadores.p2.ficha}} onReiniciar={()=>{setPartida(np(partida_inicial));setAcoes([]);setUltimo(null)}}/>"
if old not in s: print('ERRO: ModalFimPartida nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY