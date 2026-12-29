#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''const np=(p:PartidaTatica):PartidaTatica=>({...p,shikigami:p.shikigami??estadoShikigamiVazio(),condicao:p.condicao??estadoCondicaoVazio()});'''
new=r'''const np=(p:PartidaTatica):PartidaTatica=>({...p,shikigami:p.shikigami??estadoShikigamiVazio(),condicao:p.condicao??estadoCondicaoVazio(),distancia:p.distancia??1});'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY