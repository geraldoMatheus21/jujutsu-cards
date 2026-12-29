#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'setReacaoPendente' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="replay_payload,reacao_pendente=null,cartas_reacao_defensor=[]"
b="replay_payload,reacao_pendente: reacao_pendente_prop = null,cartas_reacao_defensor=[]"
c="const[ultimo,setUltimo]=useState<{ok:boolean;motivo?:string}|null>(null);"
d=c+"\nconst[reacao_pendente,setReacaoPendente]=useState<ReacaoPendente|null>(reacao_pendente_prop);\nconst[reacao_dano,setReacaoDano]=useState<{dano_bruto:number;dano_final:number}|null>(null);"
if a not in s or c not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a,b,1).replace(c,d,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY