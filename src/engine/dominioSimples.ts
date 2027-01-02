/** Domínio Simples — postura de carga, imunidade e saque (Cadastro). */
export interface DominioSimplesEstado { carga: number; turnos: number; ativo: boolean }

export function iniciarDominioSimples(): DominioSimplesEstado { return { carga: 0, turnos: 0, ativo: false }; }

export function carregarDominioSimples(ds: DominioSimplesEstado): DominioSimplesEstado {
  return { ...ds, carga: Math.min(1, ds.carga + 1), ativo: true, turnos: ds.turnos + 1 };
}

export function imunidadeDominioSimples(ds: DominioSimplesEstado): boolean {
  return ds.ativo && ds.carga >= 1 && ds.turnos <= 5;
}

export function podeManterDominioSimples(ds: DominioSimplesEstado): boolean { return ds.turnos < 5; }

export function liberarSaque(ds: DominioSimplesEstado, casas = 5): { ok: boolean; casas: number } {
  if (!ds.ativo || ds.carga < 1) return { ok: false, casas: 0 };
  return { ok: true, casas: Math.min(5, casas) };
}

export function dominioSimplesNativo(tecnicasBarreira: number, novoEstiloSombra: boolean): boolean {
  return novoEstiloSombra || tecnicasBarreira >= 2;
}
