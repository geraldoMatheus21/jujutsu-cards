#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]
s=open(p,encoding='utf-8').read()
if 'fora_de_alcance (${tecnica.alcance}' in s: print('SKIP: ja aplicado'); sys.exit(0)
old=r'''  const tecnica = buscarTecnica(carta.id);
  if (!tecnica) {
    return { ok: false, motivo: `tecnica_nao_encontrada (${carta.id})`, partida, logs };
  }'''
new=old+r'''

  if (!emAlcance(tecnica.alcance, (partida as any).distancia ?? 1)) {
    return { ok: false, motivo: `fora_de_alcance (${tecnica.alcance}, distância=${(partida as any).distancia ?? 1})`, partida, logs };
  }'''
if old not in s: print('ERRO: trecho tecnica nao encontrado'); sys.exit(1)
s=s.replace(old,new,1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY
