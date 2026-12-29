#!/usr/bin/env bash
set -eu
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
old=r'''const[cursor,setCursor]=useState<ReplayCursor|null>(()=>replay_payload?criarCursor(replay_payload):null);'''
new=r'''const[cursor,setCursor]=useState<ReplayCursor|null>(()=>replay_payload?criarCursor(replay_payload):null);
const[ultimo,setUltimo]=useState<{ok:boolean;motivo?:string}|null>(null);'''
if new in s: print('SKIP: ja aplicado')
elif old not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
else:
    open(p,'w',encoding='utf-8').write(s.replace(old,new,1)); print('OK:',p)
PY