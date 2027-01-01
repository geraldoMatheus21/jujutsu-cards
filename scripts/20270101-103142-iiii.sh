#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/turno.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if '_regenEA' in s: print('SKIP: ja aplicado'); sys.exit(0)
a="  // --- 5. Montar estado final ---"
if a not in s: print('ERRO: ancora fase final nao encontrada'); sys.exit(1)
ins = """  // --- 4b. Regeneracao passiva de EA ---
  const _regenEA = Math.max(1, Math.round(novo_jogador.ea_max * 0.05));
  if (novo_jogador.ea_atual < novo_jogador.ea_max) {
    novo_jogador = { ...novo_jogador, ea_atual: Math.min(novo_jogador.ea_max, novo_jogador.ea_atual + _regenEA) };
    logs.push({ turno: partida.turno_atual, fase: 'inicio', tipo: 'ea_ganho', mensagem: `Regeneração de EA: +${_regenEA}`, autor: jogador_id, payload: { ganho: _regenEA } });
  }

"""
s=s.replace(a, ins+a, 1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
