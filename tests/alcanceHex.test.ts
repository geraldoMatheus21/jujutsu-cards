import { describe, it, expect } from 'vitest';
import { hexesEmAlcance, hexesComLoS } from '../src/engine/alcanceHex';
describe('alcanceHex', () => {
  it('alcance 1 = 7 hexes', () => { expect(hexesEmAlcance({ q: 0, r: 0 }, 1).length).toBe(7); });
  it('LoS sem bloqueio', () => { expect(hexesComLoS({ q: 0, r: 0 }, 1, new Set()).length).toBe(7); });
});
