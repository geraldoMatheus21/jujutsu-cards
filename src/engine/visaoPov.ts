import type { PartidaEstado } from '../types/game';
import { hexDistance, hexKey, type Hex } from './hexGrid';
export function hexesVisiveis(p: PartidaEstado, id: 'p1' | 'p2', raio = 2): string[] {
  const obs: Hex = p.posicao_hex?.[id] ?? { q: 0, r: 0 };
  const out: string[] = [];
  for (let q = -8; q <= 8; q++) for (let r = -8; r <= 8; r++) { const h = { q, r }; if (hexDistance(obs, h) <= raio) out.push(hexKey(h)); }
  return out;
}
