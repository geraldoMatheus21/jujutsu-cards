import type { Carta } from './deck';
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
