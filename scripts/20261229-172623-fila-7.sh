#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'cartasDef' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="const rcand=useMemo("
b="const cartasDef=useMemo(()=>cartas_reacao_defensor.length?cartas_reacao_defensor:cartasReacaoDoRules(),[cartas_reacao_defensor]);\n"+a
c="listarReacoesValidas(cartas_reacao_defensor,ctx)"
d="listarReacoesValidas(cartasDef,ctx)"
e="[reacao_pendente,cartas_reacao_defensor,partida]"
f="[reacao_pendente,cartasDef,partida]"
if a not in s or c not in s or e not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a,b,1).replace(c,d,1).replace(e,f,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY