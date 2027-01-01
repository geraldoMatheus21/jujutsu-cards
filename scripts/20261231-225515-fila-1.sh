#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/condicaoRules.ts" <<'PY'
import sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
if 'mapearQuebra' in s: print('SKIP: ja aplicado'); sys.exit(0)
s=s.replace("export function cartasCondicaoDoRules(): CartaCondicao[] {", """const MAPA_QUEBRA: Record<string, string> = { alvo_zera_ea: 'ea_conjurador_zerada', conjurador_nocauteado: 'pv_alvo_zerado', dano_critico_no_conjurador: 'pv_alvo_zerado' };
function mapearQuebra(xs?: string[]): CartaCondicao['condicao_quebra'] {
  if (!xs) return undefined;
  for (const x of xs) { const t = MAPA_QUEBRA[x]; if (t) return { tipo: t as any }; }
  return undefined;
}
export function cartasCondicaoDoRules(): CartaCondicao[] {""",1)
s=s.replace("interface CartaCondicaoRules {", "interface CartaCondicaoRules {\n  condicoes_encerramento?: string[];",1)
s=s.replace("out.push({ id: c.id, nome: c.nome, descricao: c.descricao, duracao_rodadas: c.duracao_rodadas, modificadores_globais: mods });", "out.push({ id: c.id, nome: c.nome, descricao: c.descricao, duracao_rodadas: c.duracao_rodadas, modificadores_globais: mods, condicao_quebra: mapearQuebra(c.condicoes_encerramento) });",1)
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY