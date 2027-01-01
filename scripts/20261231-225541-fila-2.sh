#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'fora_de_alcance (${alcance})' in s: print('SKIP: ja aplicado'); sys.exit(0)
pat=re.compile(r"const alcance =\s*\n\s*typeof alcance_raw === 'string' \? alcance_raw : 'media';")
m=pat.search(s)
if not m: print('ERRO: bloco alcance (boneco) nao encontrado'); sys.exit(1)
ins="\n\n  if (!emAlcance(alcance, (partida as any).distancia ?? 1)) {\n    return { ok: false, motivo: `fora_de_alcance (${alcance})`, partida, logs };\n  }"
s=s[:m.end()]+ins+s[m.end():]
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY