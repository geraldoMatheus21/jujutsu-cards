import type { Carta } from './deck';
import { buildCartasDistribuiveis } from './deckBuilder';

export interface DeckOption { id: string; nome: string; cartas: Carta[] }

export function decksDisponiveis(): DeckOption[] {
  const todas = buildCartasDistribuiveis();
  return [{ id: 'todas', nome: `Todas (${todas.length})`, cartas: todas }];
}

export function sortearDeck(_excluirId?: string, rng: () => number = Math.random): DeckOption {
  const todas = decksDisponiveis();
  return todas[Math.floor(rng() * todas.length)] ?? todas[0];
}
