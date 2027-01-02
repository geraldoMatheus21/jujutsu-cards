import { describe, it, expect } from 'vitest';
import { podeClicarHex, hexValidoParaMover } from '../src/engine/cliqueHex';
describe('cliqueHex', () => {
  it('guard cpu', () => { expect(podeClicarHex(true, false)).toBe(false); expect(podeClicarHex(false, false)).toBe(true); });
  it('mover adjacente', () => { expect(hexValidoParaMover({ q: 0, r: 0 }, { q: 1, r: 0 }, 5)).toBe(true); });
});
