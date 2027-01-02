import { hexDistance, type Hex } from './hexGrid';

/** Slot 37 — guard do clique no hex */
export function podeClicarHex(vezCpu: boolean, encerrada: boolean): boolean { return !vezCpu && !encerrada; }

export function hexValidoParaMover(de: Hex, para: Hex, raio: number): boolean {
  return hexDistance(de, para) === 1 && hexDistance({ q: 0, r: 0 }, para) <= raio;
}
