import rulesGlobal from '../../data/config/rules-global.json';
import type { CartaCondicao } from './condicao';

interface CartaCondicaoRules {
  condicoes_encerramento?: string[];
  id: string;
  nome: string;
  descricao?: string;
  duracao_rodadas: number;
  modificadores_globais?: Record<string, unknown>;
}

const MAPA_QUEBRA: Record<string, string> = { alvo_zera_ea: 'ea_conjurador_zerada', conjurador_nocauteado: 'pv_alvo_zerado', dano_critico_no_conjurador: 'pv_alvo_zerado' };
function mapearQuebra(xs?: string[]): CartaCondicao['condicao_quebra'] {
  if (!xs) return undefined;
  for (const x of xs) { const t = MAPA_QUEBRA[x]; if (t) return { tipo: t as any }; }
  return undefined;
}
export function cartasCondicaoDoRules(): CartaCondicao[] {
  const raw = (rulesGlobal as unknown as { cartas?: { tipos?: { condicao?: { cartas?: CartaCondicaoRules[] } } } }).cartas?.tipos?.condicao?.cartas ?? [];
  const out: CartaCondicao[] = [];
  for (const c of raw) {
    const mods: Record<string, number> = {};
    for (const [k, v] of Object.entries(c.modificadores_globais ?? {})) {
      if (typeof v === 'number') mods[k] = v;
    }
    out.push({ id: c.id, nome: c.nome, descricao: c.descricao, duracao_rodadas: c.duracao_rodadas, modificadores_globais: mods, condicao_quebra: mapearQuebra(c.condicoes_encerramento) });
  }
  return out;
}
