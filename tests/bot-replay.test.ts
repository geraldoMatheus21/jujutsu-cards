import { describe, it, expect } from 'vitest';
import { visivelParaBot } from '../src/engine/botPov';
import { heuristicaPersonagem } from '../src/engine/botHeuristicas';
import { gerarSnapshot } from '../src/engine/replaySnapshot';
describe('bot/replay', () => {
  it('visao', () => { expect(visivelParaBot({ olhos: { q: 0, r: 0 }, raioVisao: 2, raioEa: 0, bloqueados: new Set() }, { q: 1, r: 0 })).toBe(true); });
  it('heuristica', () => { expect(heuristicaPersonagem('Megumi', { distancia: 2, eaPct: 0.5 }).acao).toBe('invocar_shikigami'); });
  it('snapshot', () => { const s = gerarSnapshot({ turno_atual: 3, posicao_hex: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } }, jogadores: { p1: { pv_atual: 100, pv_max: 100, estado_foguinho: 'OFF' }, p2: { pv_atual: 50, pv_max: 100, estado_foguinho: 'ON' } } } as any); expect(s.turno).toBe(3); expect(s.alma.p1).toBe(4); });
});
