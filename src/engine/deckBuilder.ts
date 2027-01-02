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

export function buildCartasDistribuiveis(): Carta[] {
  const rg = getRulesGlobal() as any;
  const cartas: Carta[] = buildArteMarcialDeck();
  const tipos = rg.cartas?.tipos ?? {};

  const adicionar = (carta: Carta) => {
    if (!cartas.some((c) => c.id === carta.id)) cartas.push(carta);
  };

  for (const [tipo, cfg] of Object.entries(tipos)) {
    if (!cfg || typeof cfg !== 'object') continue;
    const regra = cfg as any;
    if (regra.exclusiva === true || regra.distribuivel !== true) continue;

    for (const raw of regra.cartas ?? []) {
      adicionar({
        id: String(raw.id),
        nome: String(raw.nome ?? raw.id),
        tipo: tipo as Carta['tipo'],
        raridade: 1,
        efeito: {
          ...raw,
          custo_ea: raw.custo_ea ?? 0,
        },
      });
    }
  }

  for (const item of Object.values(rg.itens ?? {})) {
    const raw = item as any;
    if (raw.tipo_carta !== 'ferramenta') continue;
    adicionar({
      id: String(raw.id),
      nome: String(raw.nome ?? raw.id),
      tipo: 'ferramenta',
      raridade: (raw.raridade ?? 1) as Carta['raridade'],
      efeito: raw.efeito ?? {},
    });
  }

  return cartas;
}

// ============================================================
// Slot 18 — Deck de Feiticeiros x Baralho Esporádico
// ============================================================
export function buildDeckFeiticeiros(): Carta[] {
  return buildCartasDistribuiveis().filter((c) => c.tipo === 'arte_marcial');
}

export function buildBaralhoEsporadico(): Carta[] {
  return buildCartasDistribuiveis().filter((c) => c.tipo !== 'arte_marcial');
}
