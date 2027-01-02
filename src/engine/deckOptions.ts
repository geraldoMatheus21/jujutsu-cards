import type { Carta } from './deck';
import { buildCartasDistribuiveis } from './deckBuilder';

export interface DeckOption { id: string; nome: string; cartas: Carta[] }

export const ARCOS_CANONICOS = [
  'Morte do Feto Amaldiçoado',
  'Incidente de Shibuya',
  'Jogo do Abate',
  'Limite Infinito',
] as const;

export function decksDisponiveis(): DeckOption[] {
  const todas = buildCartasDistribuiveis();
  const base: DeckOption = { id: 'todas', nome: `Todas (${todas.length})`, cartas: todas };
  const porArco: DeckOption[] = ARCOS_CANONICOS.map((nome, i) => {
    const cartas = todas.filter((c) => {
      const e = (c.efeito ?? {}) as Record<string, unknown>;
      const a = e.arc ?? e.arco;
      return a === undefined || a === nome;
    });
    return { id: `arco-${i + 1}`, nome, cartas };
  });
  return [base, ...porArco];
}

export function sortearDeck(_excluirId?: string, rng: () => number = Math.random): DeckOption {
  const todas = decksDisponiveis();
  return todas[Math.floor(rng() * todas.length)] ?? todas[0];
}
