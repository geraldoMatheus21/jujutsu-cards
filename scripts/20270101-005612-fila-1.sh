#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/ArenaCombateTatico.tsx" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'auto-swap' in s: print('SKIP: ja aplicado'); sys.exit(0)
old="setPartida({...r.partida,log_combate:[...r.partida.log_combate,...r.logs]});"
new="{/* auto-swap */const na=opDe(r.partida.jogador_ativo);setPartida({...r.partida,log_combate:[...r.partida.log_combate,...r.logs],jogador_ativo:na,oponente:opDe(na),turno_atual:r.partida.turno_atual+1});}"
if old not in s: print('ERRO: setPartida do exec nao encontrado'); sys.exit(1)
s=s.replace(old,new,1); open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY