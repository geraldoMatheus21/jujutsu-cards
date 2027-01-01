#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/engine/deckOptions.ts" <<'PY'
import sys,os
p=sys.argv[1]
if os.path.exists(p): print('SKIP: ja existe'); sys.exit(0)
s=r'''import type { Carta } from './deck';
import { buildArteMarcialDeck } from './deckBuilder';

export interface DeckOption { id: string; nome: string; cartas: Carta[] }

export function decksDisponiveis(): DeckOption[] {
  const todas = buildArteMarcialDeck();
  const out: DeckOption[] = [{ id: 'arte-marcial', nome: 'Arte Marcial (16)', cartas: todas }];
  const porArte = new Map<string, Carta[]>();
  for (const c of todas) {
    const k = String((c.efeito as any)?.arte_id ?? 'x');
    const arr = porArte.get(k) ?? [];
    arr.push(c); porArte.set(k, arr);
  }
  let i = 1;
  for (const [k, arr] of porArte) out.push({ id: k, nome: 'Deck ' + i++ + ' (' + arr.length + ')', cartas: arr });
  return out;
}

export function sortearDeck(excluirId?: string, rng: () => number = Math.random): DeckOption {
  const ds = decksDisponiveis().filter((d) => d.id !== excluirId);
  return ds[Math.floor(rng() * ds.length)] ?? decksDisponiveis()[0];
}
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY