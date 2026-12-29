#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/condicaoRules.ts" <<'PY'
import sys,os
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
s=r'''import rulesGlobal from '../../data/config/rules-global.json';
import type { CartaCondicao } from './condicao';

interface CartaCondicaoRules {
  id: string;
  nome: string;
  descricao?: string;
  duracao_rodadas: number;
  modificadores_globais?: Record<string, unknown>;
}

export function cartasCondicaoDoRules(): CartaCondicao[] {
  const raw = (rulesGlobal as unknown as { cartas?: { tipos?: { condicao?: { cartas?: CartaCondicaoRules[] } } } }).cartas?.tipos?.condicao?.cartas ?? [];
  const out: CartaCondicao[] = [];
  for (const c of raw) {
    const mods: Record<string, number> = {};
    for (const [k, v] of Object.entries(c.modificadores_globais ?? {})) {
      if (typeof v === 'number') mods[k] = v;
    }
    out.push({ id: c.id, nome: c.nome, descricao: c.descricao, duracao_rodadas: c.duracao_rodadas, modificadores_globais: mods });
  }
  return out;
}
'''
open(p,'w',encoding='utf-8').write(s)
print('OK:',p)
PY