#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'raioHex' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="const encerrada=partida.encerrada;"
if a not in s: print('ERRO: ancora encerrada nao encontrada'); sys.exit(1)
s=s.replace(a, "const _totalMaos=ativo?_totalMaos0:0;" if False else a, 1)
anchor="const encerrada=partida.encerrada;const ativo="
if anchor not in s: print('ERRO: linha encerrada/ativo nao encontrada'); sys.exit(1)
s=s.replace(anchor, "const encerrada=partida.encerrada;const _totalMaos=(partida.jogadores.p1.cartas_mao.length+partida.jogadores.p2.cartas_mao.length);const raioHex=Math.max(2,Math.min(10,Math.ceil(_totalMaos/2)+2));const ativo=", 1)
b="<TabuleiroHex raio={5}"
if b in s: s=s.replace(b, "<TabuleiroHex raio={raioHex}", 1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
