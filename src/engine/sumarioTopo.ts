import type { PartidaEstado } from '../types/game';
import { segmentosAlma } from '../types/game';
export interface TopoSlotS { nome: string; segmentos: number; vivo: boolean }
export function slotsTopo(p: PartidaEstado): { timeP1: TopoSlotS[]; timeP2: TopoSlotS[] } {
  const s = (id: 'p1' | 'p2'): TopoSlotS => { const j = p.jogadores[id]; return { nome: j.ficha.name, segmentos: segmentosAlma(j.pv_atual, j.pv_max), vivo: j.pv_atual > 0 }; };
  return { timeP1: [s('p1')], timeP2: [s('p2')] };
}
