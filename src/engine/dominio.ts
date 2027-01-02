/** Expansão de Domínio — regras do Cadastro de Feiticeiros. */
export type ArquetipoDominio = 1 | 2 | 3;

export const DOMINIO_CUSTO_PCT_EA = 0.25;
export const DOMINIO_ALMA_MAX_SEGMENTOS = 2;

export function custoEaDominio(ea_max: number): number { return Math.round(ea_max * DOMINIO_CUSTO_PCT_EA); }

export function podeExpandirDominio(alma_segmentos: number, ea_atual: number, ea_max: number, ja_ativo: boolean): { ok: boolean; motivo?: string } {
  if (ja_ativo) return { ok: false, motivo: 'dominio_ja_ativo' };
  if (alma_segmentos > DOMINIO_ALMA_MAX_SEGMENTOS) return { ok: false, motivo: 'alma_acima_de_50pct' };
  if (ea_atual < custoEaDominio(ea_max)) return { ok: false, motivo: 'ea_insuficiente' };
  return { ok: true };
}
