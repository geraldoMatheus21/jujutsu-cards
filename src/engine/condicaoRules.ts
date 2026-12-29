import rulesGlobal from '../../data/config/rules-global.json';
import type { CartaCondicao } from './condicao';

interface CartaCondicaoRules {
  id: string;
  nome: string;
  descricao?: string;
  duracao_rodadas: number;
  modificadores_globais?: Record<string, unknown>;
}

export function cartasCondicaoDoRules(): CartaCondicao[] {
  const raw = (rulesGlobal as unknown as { cartas?: { tipos?: { condicao?: { cartas?: CartaCondicaoRules[] } } } }).cartas?.tipos?.condicao?.cartas ?? [];
  const out: CartaCondicao[] = [];
  for (const c of raw) {
    const mods: Record<string, number> = {};
    for (const [k, v] of Object.entries(c.modificadores_globais ?? {})) {
      if (typeof v === 'number') mods[k] = v;
    }
    out.push({ id: c.id, nome: c.nome, descricao: c.descricao, duracao_rodadas: c.duracao_rodadas, modificadores_globais: mods });
  }
  return out;
}
