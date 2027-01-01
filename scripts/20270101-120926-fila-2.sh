#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/acao.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'specSkill(tecnica.id)' in s: print('SKIP: ja aplicado'); sys.exit(0)
i=s.find('function acaoArteMarcial')
if i<0: print('ERRO: acaoArteMarcial nao encontrada'); sys.exit(1)
head, seg = s[:i], s[i:]
a="  if (!tecnica) {\n    return { ok: false, motivo: `tecnica_nao_encontrada (${carta.id})`, partida, logs };\n  }"
if a not in seg: print('ERRO: bloco tecnica nao encontrado'); sys.exit(1)
seg=seg.replace(a, a+"\n\n  const sp = specSkill(tecnica.id);",1)
b="const dano_bruto = getDanoTecnica(atacante_pos, tecnica.modificador_dano, nivel);"
if b in seg: seg=seg.replace(b, "const dano_bruto = getDanoTecnica(atacante_pos, tecnica.modificador_dano, nivel) * (sp?.crit_mult ?? 1);",1)
c="  if (!acertou) {"
if c in seg: seg=seg.replace(c, "  if (!acertou && !sp?.critico_garantido) {",1)
open(p,'w',encoding='utf-8').write(head+seg); print('OK:',p)
PY