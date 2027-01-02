import type { PartidaEstado, IdJogador } from '../types/game';
export function alvoEmFoco(p: PartidaEstado): { id: IdJogador; nome: string } | null {
  const o = p.jogadores[p.oponente];
  if (!o || o.pv_atual <= 0) return null;
  return { id: p.oponente, nome: o.ficha.name };
}
