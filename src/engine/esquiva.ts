import { aplicarEsquiva } from './mitigacao';
export function resolverEsquiva(dano: number, chance: number, rng: () => number = Math.random): number {
  return aplicarEsquiva(dano, chance, rng).dano;
}
