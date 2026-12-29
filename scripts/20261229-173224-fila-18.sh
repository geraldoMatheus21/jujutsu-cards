#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'reducao_dano_recebido' in s: print('SKIP: ja aplicado'); sys.exit(0)
a1="import { mitigarComSwitch } from './mitigacao';"
b1=a1+"\nimport { modificadoresAgregados, estadoCondicaoVazio } from './condicao';"
a2="  const alvo = partida.jogadores[id_alvo];\n\n  const res = mitigarComSwitch({"
b2="  const alvo = partida.jogadores[id_alvo];\n\n  const _cm = modificadoresAgregados(((partida as any).condicao ?? estadoCondicaoVazio()));\n  const _rd = typeof _cm.reducao_dano_recebido === 'number' ? _cm.reducao_dano_recebido : 0;\n  if (_rd > 0) dano_bruto = dano_bruto * (1 - _rd);\n\n  const res = mitigarComSwitch({"
if a1 not in s or a2 not in s: print('ERRO: trecho nao encontrado'); sys.exit(1)
s=s.replace(a1,b1,1).replace(a2,b2,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY