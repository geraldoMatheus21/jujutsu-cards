import type { IdJogador, IntencaoAcao, JogadorEstado } from '../types/game';
import type { PartidaTatica } from './integradorTatico';
import type { ShikigamiSeed } from './shikigami';

export const SWITCH_LIMIAR_EA_PCT = 0.4;
export const EA_MIN_SKILL_PCT = 0.2;

const RB = 1;
const RA = 5;
const RVR = 12;
const R73 = 1;
const RP = 5;
const RG = 12;

export interface BotDecisao {
  intencao: IntencaoAcao;
  aproximar_casas?: number;
  ligar_switch_agora?: boolean;
  motivo: string;
}

export type PersonagemBot = 'gojo' | 'nanami' | 'megumi' | 'nobara' | 'yuji' | 'outro';

function det(j: JogadorEstado): PersonagemBot {
  const skills = new Set(j.ficha.skills.map((s) => s.id));
  const vocacao = j.ficha.schema_slots['8_vocacao'] ?? [];
  if (vocacao.includes('Mestre de Shikigami')) { return 'megumi'; }
  if (skills.has('proporcao-7-3') || skills.has('hora-extra')) { return 'nanami'; }
  if (skills.has('atirar-prego') || skills.has('grampo')) { return 'nobara'; }
  if (skills.has('azul') || skills.has('vazio-roxo')) { return 'gojo'; }
  const id = String(j.ficha.id).toLowerCase();
  if (id.includes('gojo')) { return 'gojo'; }
  if (id.includes('nanami')) { return 'nanami'; }
  if (id.includes('megumi')) { return 'megumi'; }
  if (id.includes('nobara')) { return 'nobara'; }
  if (id.includes('yuji')) { return 'yuji'; }
  return skills.size === 0 ? 'yuji' : 'outro';
}

const eaP = (j: JogadorEstado): number => j.ea_max > 0 ? j.ea_atual / j.ea_max : 0;
const naMao = (j: JogadorEstado, id: string): boolean => j.cartas_mao.some((c) => c.id === id);
const opDe = (id: IdJogador): IdJogador => id === 'p1' ? 'p2' : 'p1';

const passar = (motivo: string, aproximar_casas?: number): BotDecisao => {
  const decisao: BotDecisao = { intencao: { tipo: 'passar' }, motivo };
  if (aproximar_casas && aproximar_casas > 0) decisao.aproximar_casas = aproximar_casas;
  return decisao;
};

const basico = (_jogador: JogadorEstado, oponente: IdJogador, distancia: number): BotDecisao => {
  if (distancia <= RB) {
    return { intencao: { tipo: 'ataque_basico', alvo_id: oponente }, motivo: `ataque_basico (dist=${distancia})` };
  }
  return passar(`fora-de-alcance (dist=${distancia})`, 1);
};

function rngBot(nivel: number, id: string, carta: string): number {
  let hash = nivel * 31 + id.length * 17 + carta.length * 13;
  hash = (hash ^ (hash >>> 16)) * 0x45d9f3b;
  hash = (hash ^ (hash >>> 16)) * 0x45d9f3b;
  return ((hash ^ (hash >>> 16)) >>> 0) / 4294967295;
}

function cartaAtacavel(jogador: JogadorEstado, oponente: IdJogador, distancia: number, nivel: number): BotDecisao | null {
  const cartas = jogador.cartas_mao.filter((c) =>
    c.tipo === 'arte_marcial' || c.tipo === 'esquiva' || c.tipo === 'tecnica_inata'
  );
  if (cartas.length === 0 || distancia > 12) return null;

  const ordenadas = [...cartas].sort((a, b) =>
    Number((b.efeito as Record<string, unknown>)?.modificador_dano ?? 0)
      - Number((a.efeito as Record<string, unknown>)?.modificador_dano ?? 0)
  );
  const carta = (distancia <= 1 ? cartas : ordenadas)[0];
  if (!carta) return null;

  const agressividade = nivel >= 4 ? 0.8 : nivel >= 2 ? 0.55 : 0.35;
  if (rngBot(nivel, jogador.id_jogador, carta.id) > agressividade) return null;

  return {
    intencao: { tipo: 'arte_marcial', alvo_id: oponente, carta_id: carta.id },
    motivo: `nível ${nivel}: ${carta.nome}`,
  };
}

function dMeg(p: PartidaTatica, b: JogadorEstado, oi: IdJogador, dist: number, seeds: Record<string, ShikigamiSeed>): BotDecisao {
  const tokens = p.shikigami?.tokens ?? [];
  const meus = tokens.filter((t) => t.invocador === b.id_jogador);
  if (meus.length > 0) {
    const token = meus[0];
    if ((token.comando_disponivel_em_turno ?? 0) > p.turno_atual) {
      return basico(b, oi, dist);
    }
    const comando = token.id === 'sh-cao-divino'
      ? 'atacar'
      : token.id === 'sh-nue'
        ? 'choque'
        : token.id === 'sh-orochi'
          ? 'morder'
          : 'atacar';
    return {
      intencao: { tipo: 'tecnica', alvo_id: oi, parametros: { shikigami_id: token.id, comando } },
      motivo: `${token.nome}: ${comando}`,
    };
  }
  const seedsOrdenadas = Object.values(seeds).sort((a, c) => a.custo_invocacao_ea - c.custo_invocacao_ea);
  for (const seed of seedsOrdenadas) {
    const custo = seed.custo_invocacao_ea * b.custo_ea_mult;
    if (b.ea_atual >= custo && b.estado_foguinho === 'ON') {
      return { intencao: { tipo: 'tecnica', alvo_id: oi, parametros: { shikigami_id: seed.id } }, motivo: `invocar ${seed.nome}` };
    }
  }
  return basico(b, oi, dist);
}

function dNob(b: JogadorEstado, oi: IdJogador, dist: number, ep: number): BotDecisao {
  const pregos = b.pregos_cravados.length;
  if (naMao(b, 'grampo') && pregos >= 2 && ep > EA_MIN_SKILL_PCT && dist <= RG) {
    return { intencao: { tipo: 'grampo', alvo_id: oi }, motivo: `grampo (${pregos} pregos)` };
  }
  if (naMao(b, 'atirar-prego') && dist <= RP) {
    const comEa = ep > 0.3;
    return { intencao: { tipo: 'atirar_prego', alvo_id: oi, parametros: { com_ea: comEa } }, motivo: comEa ? 'prego com EA' : 'prego sem EA' };
  }
  return basico(b, oi, dist);
}

function dNan(b: JogadorEstado, oi: IdJogador, dist: number, ep: number): BotDecisao {
  if (!b.pacto_usado && !b.pacto_ativo) {
    const categoria = b.ficha.schema_slots['2_categoria_taxonomica'] ?? [];
    if (categoria.some((c) => /restri|pacto/i.test(c))) {
      return { intencao: { tipo: 'ativar_pacto', alvo_id: oi }, motivo: 'ativar pacto' };
    }
  }
  if (naMao(b, 'proporcao-7-3') && b.pacto_ativo && dist <= R73 && ep > EA_MIN_SKILL_PCT) {
    return { intencao: { tipo: 'arte_marcial', alvo_id: oi, carta_id: 'proporcao-7-3' }, motivo: '7:3' };
  }
  if (naMao(b, 'hora-extra') && b.pacto_ativo && dist <= R73 && ep > EA_MIN_SKILL_PCT) {
    return { intencao: { tipo: 'arte_marcial', alvo_id: oi, carta_id: 'hora-extra' }, motivo: 'hora extra' };
  }
  return basico(b, oi, dist);
}

function dGoj(b: JogadorEstado, oi: IdJogador, dist: number, ep: number): BotDecisao {
  if (naMao(b, 'azul') && dist <= RA && ep > EA_MIN_SKILL_PCT) {
    const tipo = dist > 1 ? 'puxar' : 'empurrar';
    return { intencao: { tipo: 'arte_marcial', alvo_id: oi, carta_id: 'azul', parametros: { deslocamento_tipo: tipo } }, motivo: `azul (${tipo})` };
  }
  if (naMao(b, 'vazio-roxo') && dist <= RVR && ep > 0.5) {
    return { intencao: { tipo: 'arte_marcial', alvo_id: oi, carta_id: 'vazio-roxo' }, motivo: 'vazio roxo' };
  }
  return basico(b, oi, dist);
}

export function decidirAcaoBot(
  p: PartidaTatica,
  id: IdJogador,
  seeds: Record<string, ShikigamiSeed> = {},
  nivel = 3
): BotDecisao {
  const b = p.jogadores[id];
  const oi = opDe(id);
  const dist = typeof p.distancia === 'number' ? p.distancia : 1;
  const ep = eaP(b);
  const ligarSwitch = b.estado_foguinho !== 'ON' && ep > SWITCH_LIMIAR_EA_PCT;
  const pers = det(b);

  let decisao: BotDecisao;
  const ataque = cartaAtacavel(b, oi, dist, nivel);
  if (ataque && dist <= 12) {
    decisao = ataque;
  } else {
    switch (pers) {
      case 'megumi':
        decisao = dMeg(p, b, oi, dist, seeds);
        break;
      case 'nanami':
        decisao = dNan(b, oi, dist, ep);
        break;
      case 'nobara':
        decisao = dNob(b, oi, dist, ep);
        break;
      case 'gojo':
        decisao = dGoj(b, oi, dist, ep);
        break;
      default:
        decisao = basico(b, oi, dist);
    }
  }

  if (dist > 1 && nivel >= 4 && dist <= 3) {
    decisao.aproximar_casas = Math.min(2, dist);
  } else if (dist > 1 && nivel >= 2) {
    decisao.aproximar_casas = 1;
  }
  if (ligarSwitch) decisao.ligar_switch_agora = true;
  return decisao;
}
