import { getRulesGlobal } from '../data/loader';
import type { Carta } from './deck';

export function buildArteMarcialDeck(): Carta[] {
  const rg = getRulesGlobal();
  const artes = ((rg as any).cartas?.artes_marciais?.artes ?? []) as Array<{
    id: string;
    nome: string;
    tecnicas?: Array<{
      id: string;
      nome: string;
      custo_ea: number;
      modificador_acerto: number;
      modificador_dano: number;
      alcance: string;
      efeito_adicional: Record<string, unknown> | null;
    }>;
  }>;
  const cartas: Carta[] = [];
  for (const arte of artes) {
    for (const tec of arte.tecnicas ?? []) {
      cartas.push({
        id: tec.id,
        nome: tec.nome,
        tipo: 'arte_marcial',
        raridade: 1,
        efeito: {
          arte_id: arte.id,
          custo_ea: tec.custo_ea,
          modificador_acerto: tec.modificador_acerto,
          modificador_dano: tec.modificador_dano,
          alcance: tec.alcance,
        },
      });
    }
  }
  return cartas;
}
