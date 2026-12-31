#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R" <<'PY'
import sys,os
R=sys.argv[1]
g=os.path.join(R,'src/types/game.ts'); s=open(g,encoding='utf-8').read()
if 'distancia?: number' not in s:
    a="  vencedor: IdJogador | null;\n  encerrada: boolean;\n}"
    b="  vencedor: IdJogador | null;\n  encerrada: boolean;\n  distancia?: number;\n}"
    if a not in s: print('ERRO: PartidaEstado nao encontrado'); sys.exit(1)
    s=s.replace(a,b,1); open(g,'w',encoding='utf-8').write(s)
q=os.path.join(R,'src/engine/partida.ts'); t=open(q,encoding='utf-8').read()
if 'distancia: 1' not in t:
    a2="  const estado_inicial: PartidaEstado = {\n    id_partida: config.id_partida,"
    b2="  const estado_inicial: PartidaEstado = {\n    id_partida: config.id_partida,\n    distancia: 1,"
    if a2 not in t: print('ERRO: estado_inicial nao encontrado'); sys.exit(1)
    t=t.replace(a2,b2,1); open(q,'w',encoding='utf-8').write(t)
p=os.path.join(R,'src/engine/acao.ts'); u=open(p,encoding='utf-8').read()
u=u.replace('(partida as any).distancia','partida.distancia')
open(p,'w',encoding='utf-8').write(u)
print('OK T55')
PY