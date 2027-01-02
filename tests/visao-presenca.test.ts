import { describe, it, expect } from 'vitest';
import { hexesVisiveis } from '../src/engine/visaoPov';
import { msgPresenca, mudouPresenca } from '../src/engine/presenca';
describe('visao/presenca', () => {
  it('visiveis', () => { expect(hexesVisiveis({ posicao_hex: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } } } as any, 'p1', 1).length).toBe(7); });
  it('presenca', () => { expect(mudouPresenca(false, true)).toBe(true); expect(msgPresenca('A', 'B')).toContain('A'); });
});
