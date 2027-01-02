import { describe, it, expect } from 'vitest';
import { resumoSnapshot } from '../src/engine/replayResumo';
describe('resumo snapshot', () => {
  it('formata', () => { expect(resumoSnapshot({ turno: 4, posicoes: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } }, alma: { p1: 3, p2: 2 }, switchEa: { p1: 'OFF', p2: 'ON' }, pontos_movimento: 5 })).toBe('T4 · alma 3/2 · mov 5'); });
});
