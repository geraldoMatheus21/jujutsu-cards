import type { JogadorEstado } from '../types/game';
import { segmentosAlma } from '../types/game';
import { podeExpandirDominio } from './dominio';
export function podeDominar(j: JogadorEstado): { ok: boolean; motivo?: string } {
  return podeExpandirDominio(segmentosAlma(j.pv_atual, j.pv_max), j.ea_atual, j.ea_max, false);
}
