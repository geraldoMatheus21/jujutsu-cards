#!/usr/bin/env bash
# task-28-write.sh — cria src/engine/tests/motor.test.ts
set -euo pipefail

echo "==> task-28-write: engine/tests/motor.test.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/tests/motor.test.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Suíte de testes unitários dos 7 módulos do motor (task 28).
 *
 * Cobre: mitigacao, switchEa, torcer, prego, deck, pactoVinculativo,
 * barreiraEncomendada. Casos críticos da roadmap:
 *   - ativação/desativação de pacto
 *   - estouro de pregos com ressonância (Grampo)
 *   - barreira absorvendo dano total e excedente em PV
 *   - switch de EA alternando stats
 *
 * Runner: Vitest. Zero rede, zero fs assíncrono.
 */

import { describe, it, expect } from 'vitest';
import {
  aplicarMitigacao,
  mitigarComSwitch,
  multiplicadorSwitch,
  defAtual,
} from '../mitigacao';
import {
  aplicarSwitch,
  toggleSwitch,
  type Personagem as PersonagemSwitch,
} from '../switchEa';
import {
  aplicarTorcer,
  avancarRodada,
  curarTorcer,
  podeCurarComConvencional,
  podeCurarComReversao,
  alvoPodeAtacar,
  alvoEstaMorto,
} from '../torcer';
import {
  criarEstadoAlvo,
  atirarPrego,
  grampo,
  bonecoDePalha,
  podeUsarGrampo,
  podeUsarBoneco,
} from '../prego';
import {
  embaralhar,
  criarDeck,
  sacarTopo,
  distribuirTurno,
  type Carta,
} from '../deck';
import {
  elegivel,
  podeAtivar,
  ativar,
  desativar,
  podeDesativar,
  buffsPacto,
  type PersonagemPacto,
} from '../pactoVinculativo';
import {
  criarBarreira,
  aplicarDano,
  curar,
  desfazer,
  grauParaNivel,
  eficaciaMult,
  type PersonagemBarreira,
} from '../barreiraEncomendada';

// ============================================================
// Fixtures
// ============================================================

const yujiSwitch: PersonagemSwitch = {
  id: 'yuji',
  name: 'Yuji Itadori',
  nivel_barreira: 0,
  skills: [],
  schema_slots: {
    '1_grau': '1º Grau',
    '3_pv_base': 38,
    '4_ea_base': 60,
    '5_def_base': 6,
    '6_atk_base': 8,
    '11_estado_ea_switch': {
      ui_control: 'foguinho',
      default_state: 'OFF' as const,
      targets: ['TASO', 'card'],
    },
  },
};

const gojoSwitch: PersonagemSwitch = {
  id: 'gojo',
  name: 'Satoru Gojo',
  nivel_barreira: 4,
  skills: [{ id: 'mugen' }],
  schema_slots: {
    '1_grau': 'Especial',
    '3_pv_base': 80,
    '4_ea_base': 250,
    '5_def_base': 14,
    '6_atk_base': 16,
    '11_estado_ea_switch': {
      ui_control: 'foguinho',
      default_state: 'OFF' as const,
      targets: ['TASO', 'card'],
    },
  },
};

const yujiBarreira: PersonagemBarreira = {
  id: 'yuji',
  name: 'Yuji Itadori',
  schema_slots: {
    '1_grau': '1º Grau',
    '3_pv_base': 38,
    '4_ea_base': 60,
    '7_manipulacao_ea': 'Grau 1',
    '12_nivel_luta': '1º Grau',
  },
};

const pactuante: PersonagemPacto = {
  id: 'pact-test',
  name: 'Pactuante',
  schema_slots: {
    '2_categoria_taxonomica': ['Feiticeiro', 'Pacto'],
  },
  skills: [],
  pacto_vinculativo_usado: false,
  pacto_vinculativo_ativo: false,
};

const naoPactuante: PersonagemPacto = {
  id: 'no-pact',
  name: 'Sem Pacto',
  schema_slots: {
    '2_categoria_taxonomica': ['Feiticeiro'],
  },
  skills: [],
  pacto_vinculativo_usado: false,
  pacto_vinculativo_ativo: false,
};

// ============================================================
// mitigacao
// ============================================================

describe('mitigacao', () => {
  it('multiplicadorSwitch retorna o multiplicador por grau', () => {
    expect(multiplicadorSwitch('1º Grau')).toBe(1.50);
    expect(multiplicadorSwitch('2º Grau')).toBe(1.35);
    expect(multiplicadorSwitch('3º Grau')).toBe(1.25);
    expect(multiplicadorSwitch('Especial')).toBe(1.80);
  });

  it('multiplicadorSwitch lança em grau desconhecido', () => {
    expect(() => multiplicadorSwitch('Inexistente' as any)).toThrow();
  });

  it('defAtual aplica o multiplicador quando switch ON', () => {
    expect(defAtual(6, '1º Grau', false)).toBe(6);
    expect(defAtual(6, '1º Grau', true)).toBe(9);
  });

  it('aplicarMitigacao segue a fórmula LoL (switch OFF)', () => {
    const r = aplicarMitigacao({
      dano_bruto: 100, def_base: 6, grau: '1º Grau', switch_on: false,
    });
    expect(r.def_atual).toBe(6);
    expect(r.dano_apos_mitigacao).toBeCloseTo(62.5, 4);
    expect(r.dano_final).toBeCloseTo(62.5, 4);
  });

  it('aplicarMitigacao com switch ON usa def_atual multiplicado', () => {
    const r = aplicarMitigacao({
      dano_bruto: 100, def_base: 6, grau: '1º Grau', switch_on: true,
    });
    expect(r.def_atual).toBe(9);
    expect(r.dano_apos_mitigacao).toBeCloseTo(100 * 10 / 19, 4);
  });

  it('aplicarMitigacao aplica bloqueio % e escudo absoluto', () => {
    const r = aplicarMitigacao({
      dano_bruto: 100, def_base: 0, grau: '1º Grau', switch_on: false,
      bloqueio_pct: 0.3, escudo: 10,
    });
    expect(r.dano_final).toBeCloseTo(60, 4);
  });

  it('mitigarComSwitch sem barreira = switch + LoL puro', () => {
    const r = mitigarComSwitch({
      dano_bruto: 100, def_base: 6, grau: '1º Grau', switch_on: true,
    });
    expect(r.def_atual).toBe(9);
    expect(r.dano_apos_barreira).toBe(100);
    expect(r.barreira_resultante).toBeNull();
    expect(r.barreira_quebrada).toBe(false);
    expect(r.dano_final).toBeCloseTo(100 * 10 / 19, 4);
  });

  it('mitigarComSwitch: barreira absorve dano total', () => {
    const barreira = criarBarreira(yujiBarreira);
    const r = mitigarComSwitch({
      dano_bruto: 100, def_base: 6, grau: '1º Grau', switch_on: true, barreira,
    });
    expect(r.barreira_resultante?.hp_atual).toBeCloseTo(7, 4);
    expect(r.barreira_quebrada).toBe(false);
    expect(r.dano_apos_barreira).toBe(0);
    expect(r.dano_final).toBe(0);
  });

  it('mitigarComSwitch: barreira quebra e excedente passa à armadura', () => {
    const barreira = criarBarreira(yujiBarreira);
    const r = mitigarComSwitch({
      dano_bruto: 120, def_base: 6, grau: '1º Grau', switch_on: true, barreira,
    });
    expect(r.barreira_resultante?.hp_atual).toBe(0);
    expect(r.barreira_quebrada).toBe(true);
    expect(r.dano_apos_barreira).toBeCloseTo(3, 4);
    expect(r.dano_final).toBeCloseTo(3 * 10 / 19, 4);
  });
});

// ============================================================
// switchEa
// ============================================================

describe('switchEa', () => {
  it('OFF retorna stats base sem multiplicar', () => {
    const r = aplicarSwitch(yujiSwitch, 'OFF');
    expect(r.estado).toBe('OFF');
    expect(r.multiplicador).toBe(1);
    expect(r.stats_efetivos.pv_base).toBe(38);
    expect(r.stats_efetivos.ea_base).toBe(60);
    expect(r.mugen_ativo).toBe(false);
    expect(r.custo_ea_mult).toBe(1);
  });

  it('ON multiplica stats pelo switch_ea_mult do grau', () => {
    const r = aplicarSwitch(yujiSwitch, 'ON');
    expect(r.estado).toBe('ON');
    expect(r.multiplicador).toBe(1.50);
    expect(r.stats_efetivos.pv_base).toBeCloseTo(57, 4);
    expect(r.stats_efetivos.ea_base).toBeCloseTo(90, 4);
    expect(r.stats_efetivos.def_base).toBeCloseTo(9, 4);
    expect(r.stats_efetivos.atk_base).toBeCloseTo(12, 4);
  });

  it('ON no Gojo ativa Mugen automaticamente', () => {
    const r = aplicarSwitch(gojoSwitch, 'ON');
    expect(r.mugen_ativo).toBe(true);
    expect(r.custo_ea_mult).toBeCloseTo(0.60, 4);
  });

  it('toggleSwitch inverte o estado', () => {
    expect(toggleSwitch(yujiSwitch, 'OFF').estado).toBe('ON');
    expect(toggleSwitch(yujiSwitch, 'ON').estado).toBe('OFF');
  });
});

// ============================================================
// torcer
// ============================================================

describe('torcer', () => {
  it('aplicarTorcer retorna ATIVO com contadores padrão', () => {
    const s = aplicarTorcer('alvo', 1);
    expect(s.estado).toBe('ATIVO');
    expect(s.turnos_sem_atacar_restantes).toBe(4);
    expect(s.rodadas_ate_morte_restantes).toBe(3);
    expect(s.sangramento_ativo).toBe(true);
  });

  it('avancarRodada decrementa e vira MORTO em 3 rodadas', () => {
    let s = aplicarTorcer('alvo', 1);
    s = avancarRodada(s);
    expect(s.rodadas_ate_morte_restantes).toBe(2);
    expect(s.estado).toBe('ATIVO');

    s = avancarRodada(s);
    expect(s.rodadas_ate_morte_restantes).toBe(1);
    expect(s.estado).toBe('ATIVO');

    s = avancarRodada(s);
    expect(s.estado).toBe('MORTO');
    expect(s.sangramento_ativo).toBe(false);
  });

  it('curarTorcer convencional é bloqueado se sem_cura=true', () => {
    const s = aplicarTorcer('alvo', 1, { sem_cura: true });
    const curado = curarTorcer(s, 'convencional');
    expect(curado.estado).toBe('ATIVO');
    expect(podeCurarComConvencional(s)).toBe(false);
  });

  it('curarTorcer reversão bypassa o guard sem_cura', () => {
    const s = aplicarTorcer('alvo', 1, { sem_cura: true });
    const curado = curarTorcer(s, 'reversao');
    expect(curado.estado).toBe('CURADO');
    expect(curado.sangramento_ativo).toBe(false);
  });

  it('curarTorcer convencional funciona se sem_cura=false', () => {
    const s = aplicarTorcer('alvo', 1, { sem_cura: false });
    expect(curarTorcer(s, 'convencional').estado).toBe('CURADO');
  });

  it('alvoPodeAtacar respeita turnos restantes', () => {
    let s = aplicarTorcer('alvo', 1);
    expect(alvoPodeAtacar(s)).toBe(false);
    s = avancarRodada(avancarRodada(avancarRodada(avancarRodada(s))));
    expect(alvoPodeAtacar(s)).toBe(true);
  });

  it('alvoEstaMorto detecta estado MORTO', () => {
    let s = aplicarTorcer('alvo', 1);
    expect(alvoEstaMorto(s)).toBe(false);
    s = avancarRodada(avancarRodada(avancarRodada(s)));
    expect(alvoEstaMorto(s)).toBe(true);
  });

  it('podeCurarComReversao retorna false em MORTO', () => {
    let s = aplicarTorcer('alvo', 1);
    s = avancarRodada(avancarRodada(avancarRodada(s)));
    expect(podeCurarComReversao(s)).toBe(false);
  });
});

// ============================================================
// prego
// ============================================================

describe('prego', () => {
  it('atirarPrego cria prego cravado (com EA marca)', () => {
    const r = atirarPrego(null, 'alvo', { com_ea: true });
    expect(r.estado.pregos.length).toBe(1);
    expect(r.prego.marcado_ea).toBe(true);
    expect(r.prego.cravado).toBe(true);
  });

  it('atirarPrego sem EA não marca', () => {
    const r = atirarPrego(null, 'alvo', { com_ea: false });
    expect(r.prego.marcado_ea).toBe(false);
  });

  it('grampo sem prego → alvo_sem_prego', () => {
    const r = grampo(criarEstadoAlvo('alvo'));
    expect(r.ok).toBe(false);
    expect(r.motivo).toBe('alvo_sem_prego');
  });

  it('grampo com prego sem EA → sem_prego_com_ea', () => {
    const at = atirarPrego(null, 'alvo', { com_ea: false });
    const r = grampo(at.estado);
    expect(r.ok).toBe(false);
    expect(r.motivo).toBe('sem_prego_com_ea');
  });

  it('grampo com prego EA detona e consome', () => {
    const at = atirarPrego(null, 'alvo', { com_ea: true });
    const r = grampo(at.estado);
    expect(r.ok).toBe(true);
    expect(r.pregos_detonados).toBe(1);
    expect(r.estado_pos.pregos.length).toBe(0);
  });

  it('grampo em estado misto detona só os com EA', () => {
    const a1 = atirarPrego(null, 'alvo', { com_ea: true });
    const a2 = atirarPrego(a1.estado, 'alvo', { com_ea: false });
    const a3 = atirarPrego(a2.estado, 'alvo', { com_ea: true });
    const r = grampo(a3.estado);
    expect(r.ok).toBe(true);
    expect(r.pregos_detonados).toBe(2);
    expect(r.estado_pos.pregos.length).toBe(1);
    expect(r.estado_pos.pregos[0].marcado_ea).toBe(false);
  });

  it('bonecoDePalha funciona com qualquer prego e não consome', () => {
    const at = atirarPrego(null, 'alvo', { com_ea: false });
    const r = bonecoDePalha(at.estado, 'media');
    expect(r.ok).toBe(true);
    expect(r.pregos_marcados).toBe(1);
    expect(r.estado_pos.pregos.length).toBe(1);
  });

  it('bonecoDePalha lança em alcance inválido', () => {
    const at = atirarPrego(null, 'alvo', { com_ea: true });
    expect(() => bonecoDePalha(at.estado, 'invalido')).toThrow();
  });

  it('podeUsarGrampo reflete presença de prego com EA', () => {
    const a1 = atirarPrego(null, 'alvo', { com_ea: false });
    expect(podeUsarGrampo(a1.estado)).toBe(false);
    const a2 = atirarPrego(a1.estado, 'alvo', { com_ea: true });
    expect(podeUsarGrampo(a2.estado)).toBe(true);
  });

  it('podeUsarBoneco reflete qualquer prego', () => {
    const a1 = atirarPrego(null, 'alvo', { com_ea: false });
    expect(podeUsarBoneco(a1.estado)).toBe(true);
  });
});

// ============================================================
// deck
// ============================================================

describe('deck', () => {
  const golpe = (id: string): Carta => ({
    id, nome: `Golpe ${id}`, tipo: 'arte_marcial', raridade: 1, efeito: {},
  });
  const outro = (id: string): Carta => ({
    id, nome: `Outro ${id}`, tipo: 'jujutsu', raridade: 1, efeito: {},
  });
  const exclusiva = (id: string): Carta => ({
    id, nome: `Excl ${id}`, tipo: 'dominio', raridade: 6, efeito: {},
  });

  it('embaralhar não muta o array original', () => {
    const input = [1, 2, 3, 4, 5];
    const copy = [...input];
    embaralhar(input, () => 0.5);
    expect(input).toEqual(copy);
  });

  it('embaralhar mantém os mesmos elementos', () => {
    const input = [1, 2, 3, 4, 5];
    const out = embaralhar(input, () => 0.5);
    expect(out.length).toBe(5);
    expect([...out].sort()).toEqual([1, 2, 3, 4, 5]);
  });

  it('criarDeck retorna deck embaralhado', () => {
    const deck = criarDeck([golpe('a'), golpe('b')], () => 0.5);
    expect(deck.cartas.length).toBe(2);
  });

  it('sacarTopo retira N do topo sem mutar', () => {
    const deck = criarDeck([golpe('a'), golpe('b'), golpe('c')]);
    const r = sacarTopo(deck, 2);
    expect(r.sacadas.length).toBe(2);
    expect(r.deck.cartas.length).toBe(1);
    expect(deck.cartas.length).toBe(3);
  });

  it('distribuirTurno entrega 3 golpes + 1 outro', () => {
    const pool = [
      golpe('g1'), golpe('g2'), golpe('g3'), golpe('g4'), outro('o1'),
    ];
    const r = distribuirTurno(pool);
    expect(r.golpes.length).toBe(3);
    expect(r.outros.length).toBe(1);
    expect(r.pool_restante.length).toBe(1);
    expect(r.pool_restante[0].tipo).toBe('arte_marcial');
  });

  it('distribuirTurno ignora cartas exclusivas', () => {
    const pool = [
      golpe('g1'), golpe('g2'), golpe('g3'), golpe('g4'), exclusiva('e1'),
    ];
    const r = distribuirTurno(pool);
    expect(r.golpes.length).toBe(3);
    expect(r.outros.length).toBe(0);
    expect(r.pool_restante.length).toBe(2);
    expect(r.pool_restante.some((c) => c.tipo === 'dominio')).toBe(true);
  });
});

// ============================================================
// pactoVinculativo
// ============================================================

describe('pactoVinculativo', () => {
  it('elegivel detecta categoria Pacto', () => {
    expect(elegivel(pactuante)).toBe(true);
    expect(elegivel(naoPactuante)).toBe(false);
  });

  it('podeAtivar é true em pactuante não usado', () => {
    expect(podeAtivar(pactuante)).toBe(true);
  });

  it('podeAtivar é false após uso', () => {
    const usado: PersonagemPacto = { ...pactuante, pacto_vinculativo_usado: true };
    expect(podeAtivar(usado)).toBe(false);
  });

  it('ativar seta flags e retorna buffs do rules-global', () => {
    const r = ativar(pactuante);
    expect(r.personagem.pacto_vinculativo_usado).toBe(true);
    expect(r.personagem.pacto_vinculativo_ativo).toBe(true);
    expect(r.permanente).toBe(true);
    expect(r.buffs.feitico_mult).toBeCloseTo(1.10, 4);
    expect(r.buffs.status_restricao_mult).toBeCloseTo(1.20, 4);
  });

  it('ativar lança se não elegível', () => {
    expect(() => ativar(naoPactuante)).toThrow();
  });

  it('ativar lança se já usado', () => {
    const usado: PersonagemPacto = { ...pactuante, pacto_vinculativo_usado: true };
    expect(() => ativar(usado)).toThrow();
  });

  it('desativar funciona em pacto ativo não-permanente', () => {
    const ativoNaoPerm: PersonagemPacto = {
      ...pactuante,
      pacto_vinculativo_usado: true,
      pacto_vinculativo_ativo: true,
      pacto_vinculativo_permanente: false,
    };
    const r = desativar(ativoNaoPerm);
    expect(r.personagem.pacto_vinculativo_ativo).toBe(false);
    expect(r.personagem.pacto_vinculativo_usado).toBe(true);
    expect(r.buffs_removidos.feitico_mult).toBeCloseTo(1.10, 4);
  });

  it('desativar lança se permanente', () => {
    const ativoPerm: PersonagemPacto = {
      ...pactuante,
      pacto_vinculativo_usado: true,
      pacto_vinculativo_ativo: true,
      pacto_vinculativo_permanente: true,
    };
    expect(() => desativar(ativoPerm)).toThrow();
  });

  it('desativar lança se não está ativo', () => {
    expect(() => desativar(pactuante)).toThrow();
  });

  it('podeDesativar reflete ativo + não-permanente', () => {
    const ativoNaoPerm: PersonagemPacto = {
      ...pactuante,
      pacto_vinculativo_ativo: true,
      pacto_vinculativo_permanente: false,
    };
    expect(podeDesativar(ativoNaoPerm)).toBe(true);
    const ativoPerm: PersonagemPacto = {
      ...pactuante,
      pacto_vinculativo_ativo: true,
      pacto_vinculativo_permanente: true,
    };
    expect(podeDesativar(ativoPerm)).toBe(false);
    expect(podeDesativar(pactuante)).toBe(false);
  });

  it('buffsPacto lê do rules-global', () => {
    const b = buffsPacto();
    expect(b.feitico_mult).toBeCloseTo(1.10, 4);
    expect(b.status_restricao_mult).toBeCloseTo(1.20, 4);
  });
});

// ============================================================
// barreiraEncomendada
// ============================================================

describe('barreiraEncomendada', () => {
  it('grauParaNivel mapeia graus corretamente', () => {
    expect(grauParaNivel('4º Grau')).toBe(1);
    expect(grauParaNivel('3º Grau')).toBe(2);
    expect(grauParaNivel('2º Grau')).toBe(3);
    expect(grauParaNivel('Semi-1º Grau')).toBe(4);
    expect(grauParaNivel('1º Grau')).toBe(5);
    expect(grauParaNivel('Grau 1')).toBe(5);
    expect(grauParaNivel('Especial')).toBe(6);
    expect(grauParaNivel('Especial Calamidade')).toBe(7);
  });

  it('grauParaNivel lança em grau desconhecido', () => {
    expect(() => grauParaNivel('Inexistente')).toThrow();
  });

  it('eficaciaMult lê de nivel_luta.eficacia_mult', () => {
    expect(eficaciaMult('1º Grau')).toBe(1.50);
    expect(eficaciaMult('Especial')).toBe(1.80);
  });

  it('criarBarreira calcula HP e resistência', () => {
    const b = criarBarreira(yujiBarreira);
    expect(b.hp_max).toBeCloseTo(57, 4);
    expect(b.hp_atual).toBeCloseTo(57, 4);
    expect(b.resistencia).toBe(10);
    expect(b.ativa).toBe(true);
  });

  it('aplicarDano abaixo do HP mantém barreira ativa', () => {
    const b = criarBarreira(yujiBarreira);
    const r = aplicarDano(b, 100);
    expect(r.dano_efetivo).toBeCloseTo(50, 4);
    expect(r.barreira.hp_atual).toBeCloseTo(7, 4);
    expect(r.quebrada).toBe(false);
    expect(r.dano_excedente).toBe(0);
  });

  it('aplicarDano excedente quebra a barreira', () => {
    const b = criarBarreira(yujiBarreira);
    const r = aplicarDano(b, 120);
    expect(r.dano_efetivo).toBeCloseTo(60, 4);
    expect(r.barreira.hp_atual).toBe(0);
    expect(r.barreira.ativa).toBe(false);
    expect(r.quebrada).toBe(true);
    expect(r.dano_excedente).toBeCloseTo(3, 4);
  });

  it('aplicarDano em barreira inativa passa dano inteiro como excedente', () => {
    const b = desfazer(criarBarreira(yujiBarreira));
    const r = aplicarDano(b, 50);
    expect(r.dano_efetivo).toBe(0);
    expect(r.dano_excedente).toBe(50);
    expect(r.quebrada).toBe(false);
  });

  it('curar restaura HP até hp_max', () => {
    const b = criarBarreira(yujiBarreira);
    const danificada = aplicarDano(b, 100).barreira;
    const curada = curar(danificada, 100);
    expect(curada.hp_atual).toBeCloseTo(57, 4);
  });

  it('curar não reativa barreira quebrada', () => {
    const b = criarBarreira(yujiBarreira);
    const quebrada = aplicarDano(b, 120).barreira;
    const tentativa = curar(quebrada, 10);
    expect(tentativa.ativa).toBe(false);
    expect(tentativa.hp_atual).toBe(0);
  });

  it('desfazer é idempotente', () => {
    const b = criarBarreira(yujiBarreira);
    const r1 = desfazer(b);
    const r2 = desfazer(r1);
    expect(r1.ativa).toBe(false);
    expect(r2.ativa).toBe(false);
    expect(r2.hp_atual).toBe(0);
  });
});
EOF

if [ -e "$FILE" ]; then
  if cmp -s "$TMP" "$FILE"; then echo "SKIP: $FILE já está idêntico"; exit 0; fi
  echo "ERRO: $FILE existe com conteúdo diferente — não sobrescrevo sem ler." >&2
  diff -u "$FILE" "$TMP" >&2 || true
  exit 1
fi

mkdir -p "$(dirname "$FILE")"
cp "$TMP" "$FILE"
echo "OK: $FILE criado"