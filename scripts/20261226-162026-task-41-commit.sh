#!/usr/bin/env bash
# task-42-write.sh — cria src/engine/tests/partida.test.ts
set -euo pipefail

echo "==> task-42-write: engine/tests/partida.test.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/tests/partida.test.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Testes de integração de partida completa — Jujutsu Cards (task 42).
 *
 * Cenários cobertos:
 *   1. Nobara vs Megumi — combate completo (ataque básico até encerrar)
 *   2. Yuji vs Nanami — combate completo (ataque básico até encerrar)
 *   3. Prego com EA + Grampo no contexto da partida
 *   4. Morte por Torcer (Gojo aplica, alvo morre em 3 rodadas)
 *   5. Congelamento pós-vitória (executarAcaoPartida, avancarPartida, avancarAteAcaoPartida)
 *
 * RNG determinístico (() => 0.01) — sempre acerta acerto e
 * iniciativa sempre dá p1 (d20 empate, p1 vence).
 *
 * Zero dependência externa: fixtures construídas inline, deck vazio,
 * sem I/O, sem rede.
 */

import { describe, it, expect } from 'vitest';
import {
  inicializarPartida,
  executarAcaoPartida,
  avancarPartida,
  avancarAteAcaoPartida,
  verificarTermino,
  partidaEncerrada,
  getVencedor,
} from '../partida';
import type {
  PersonagemBase,
  PartidaEstado,
} from '../../types/game';

// ============================================================
// Fixtures
// ============================================================

function makeFicha(cfg: {
  id: string;
  name: string;
  grau: '1º Grau' | '2º Grau' | '3º Grau' | 'Especial';
  nivel_luta: string;
  pv: number;
  ea: number;
  def: number;
  atk: number;
  skills?: Array<{
    id: string;
    nome: string;
    descricao: string;
    efeito: Record<string, unknown>;
  }>;
  categorias?: string[];
  nivel_barreira?: 0 | 1 | 2 | 3 | 4;
}): PersonagemBase {
  return {
    id: cfg.id,
    name: cfg.name,
    arc: 'teste',
    schema_slots: {
      '1_grau': cfg.grau,
      '2_categoria_taxonomica': cfg.categorias ?? ['Feiticeiro'],
      '3_pv_base': cfg.pv,
      '4_ea_base': cfg.ea,
      '5_def_base': cfg.def,
      '6_atk_base': cfg.atk,
      '7_manipulacao_ea': cfg.grau,
      '8_vocacao': ['Artes Marciais'],
      '9_inventario': {
        weapon_slots: 1,
        equipped_weapon: null,
        deck_capacity: 'padrao',
        pending_tasks: [],
      },
      '10_removido': null,
      '11_estado_ea_switch': {
        ui_control: 'foguinho',
        default_state: 'OFF',
        targets: ['TASO', 'card'],
      },
      '12_nivel_luta': cfg.nivel_luta,
    },
    nivel_barreira: cfg.nivel_barreira ?? 0,
    skills: cfg.skills ?? [],
    pacto_vinculativo_usado: false,
    pacto_vinculativo_ativo: false,
    pacto_vinculativo_permanente: false,
  };
}

/** RNG determinístico: sempre acerta (roll < chance) e iniciativa p1. */
const rngAcerto: () => number = () => 0.01;

// Fichas espelhando o seed (valores reais)
const nobara = makeFicha({
  id: 'nobara-kugisaki',
  name: 'Nobara Kugisaki',
  grau: '2º Grau',
  nivel_luta: '2º Grau',
  pv: 28,
  ea: 55,
  def: 4,
  atk: 6,
  skills: [
    { id: 'atirar-prego', nome: 'Atirar Prego', descricao: '', efeito: {} },
    { id: 'grampo', nome: 'Grampo', descricao: '', efeito: {} },
    {
      id: 'boneco-de-palha',
      nome: 'Boneco de Palha',
      descricao: '',
      efeito: {},
    },
  ],
});

const megumi = makeFicha({
  id: 'megumi-fushiguro',
  name: 'Megumi Fushiguro',
  grau: '2º Grau',
  nivel_luta: '2º Grau',
  pv: 28,
  ea: 70,
  def: 4,
  atk: 6,
});

const yuji = makeFicha({
  id: 'yuji-itadori',
  name: 'Yuji Itadori',
  grau: '1º Grau',
  nivel_luta: '1º Grau',
  pv: 38,
  ea: 60,
  def: 6,
  atk: 8,
});

const nanami = makeFicha({
  id: 'kento-nanami',
  name: 'Kento Nanami',
  grau: '1º Grau',
  nivel_luta: '1º Grau',
  pv: 40,
  ea: 90,
  def: 7,
  atk: 8,
});

const gojo = makeFicha({
  id: 'satoru-gojo',
  name: 'Satoru Gojo',
  grau: 'Especial',
  nivel_luta: 'Especial',
  pv: 80,
  ea: 250,
  def: 14,
  atk: 16,
  skills: [
    {
      id: 'azul-torcer',
      nome: 'Azul — Torcer',
      descricao: '',
      efeito: {
        turnos_sem_atacar: 4,
        morte_apos_rodadas: 3,
        sem_cura: true,
      },
    },
  ],
});

// ============================================================
// Helpers de simulação
// ============================================================

function duelar(
  f1: PersonagemBase,
  f2: PersonagemBase,
  maxIter: number = 200
): { estado: PartidaEstado; iteracoes: number } {
  let p = inicializarPartida(
    {
      id_partida: `test-${f1.id}-vs-${f2.id}`,
      ficha_p1: f1,
      ficha_p2: f2,
    },
    rngAcerto
  );
  let iter = 0;
  while (!p.encerrada && iter < maxIter) {
    const res = executarAcaoPartida(
      p,
      { tipo: 'ataque_basico' },
      rngAcerto
    );
    if (res.ok) p = res.partida;
    if (p.encerrada) break;
    p = avancarPartida(p);
    if (p.encerrada) break;
    p = avancarAteAcaoPartida(p);
    if (p.encerrada) break;
    iter++;
  }
  return { estado: p, iteracoes: iter };
}

// ============================================================
// Testes
// ============================================================

describe('partida — inicialização', () => {
  it('inicializa com fase de ação e ambos jogadores presentes', () => {
    const p = inicializarPartida(
      { id_partida: 'test-init', ficha_p1: yuji, ficha_p2: nanami },
      rngAcerto
    );
    expect(p.fase_atual).toBe('acao');
    expect(p.jogadores.p1).toBeDefined();
    expect(p.jogadores.p2).toBeDefined();
    expect(p.encerrada).toBe(false);
    expect(p.vencedor).toBeNull();
    expect(['p1', 'p2']).toContain(p.jogador_ativo);
    expect(p.oponente).not.toBe(p.jogador_ativo);
    expect(p.log_combate.length).toBeGreaterThan(0);
  });

  it('iniciativa com rng=0.01 dá p1 (d20 empatado, p1 vence)', () => {
    const p = inicializarPartida(
      { id_partida: 'test-ini', ficha_p1: yuji, ficha_p2: nanami },
      rngAcerto
    );
    expect(p.jogador_ativo).toBe('p1');
  });

  it('PV/EA iniciais refletem a ficha (switch OFF default)', () => {
    const p = inicializarPartida(
      { id_partida: 'test-pv', ficha_p1: yuji, ficha_p2: nanami },
      rngAcerto
    );
    expect(p.jogadores.p1.pv_atual).toBe(38);
    expect(p.jogadores.p1.ea_atual).toBe(60);
    expect(p.jogadores.p2.pv_atual).toBe(40);
    expect(p.jogadores.p2.ea_atual).toBe(90);
  });
});

describe('partida — combate completo', () => {
  it('cenário 1: Nobara vs Megumi termina com vencedor', () => {
    const { estado, iteracoes } = duelar(nobara, megumi);
    expect(estado.encerrada).toBe(true);
    expect(estado.vencedor).not.toBeNull();
    expect(['p1', 'p2']).toContain(estado.vencedor!);
    expect(iteracoes).toBeLessThan(200);
    expect(estado.jogadores.p1.pv_atual).toBeGreaterThanOrEqual(0);
    expect(estado.jogadores.p2.pv_atual).toBeGreaterThanOrEqual(0);
    const tipos = estado.log_combate.map((e) => e.tipo);
    expect(tipos).toContain('inicio_partida');
    expect(tipos).toContain('vitoria');
  });

  it('cenário 2: Yuji vs Nanami termina com vencedor', () => {
    const { estado, iteracoes } = duelar(yuji, nanami);
    expect(estado.encerrada).toBe(true);
    expect(estado.vencedor).not.toBeNull();
    expect(['p1', 'p2']).toContain(estado.vencedor!);
    expect(iteracoes).toBeLessThan(200);
    expect(estado.jogadores.p1.pv_atual).toBeGreaterThanOrEqual(0);
    expect(estado.jogadores.p2.pv_atual).toBeGreaterThanOrEqual(0);
    const tipos = estado.log_combate.map((e) => e.tipo);
    expect(tipos).toContain('inicio_partida');
    expect(tipos).toContain('vitoria');
  });

  it('não há PV negativo em nenhum jogador durante a partida', () => {
    let p = inicializarPartida(
      { id_partida: 'test-no-neg', ficha_p1: yuji, ficha_p2: nanami },
      rngAcerto
    );
    let iter = 0;
    while (!p.encerrada && iter < 200) {
      expect(p.jogadores.p1.pv_atual).toBeGreaterThanOrEqual(0);
      expect(p.jogadores.p2.pv_atual).toBeGreaterThanOrEqual(0);
      const res = executarAcaoPartida(
        p,
        { tipo: 'ataque_basico' },
        rngAcerto
      );
      if (res.ok) p = res.partida;
      expect(p.jogadores.p1.pv_atual).toBeGreaterThanOrEqual(0);
      expect(p.jogadores.p2.pv_atual).toBeGreaterThanOrEqual(0);
      if (p.encerrada) break;
      p = avancarPartida(p);
      if (p.encerrada) break;
      p = avancarAteAcaoPartida(p);
      iter++;
    }
    expect(p.encerrada).toBe(true);
  });
});

describe('partida — mecânicas específicas', () => {
  it('Nobara crava prego com EA e detona com Grampo', () => {
    let p = inicializarPartida(
      { id_partida: 'test-prego', ficha_p1: nobara, ficha_p2: megumi },
      rngAcerto
    );
    // T1: Nobara atira prego com EA
    const res1 = executarAcaoPartida(
      p,
      { tipo: 'atirar_prego', parametros: { com_ea: true } },
      rngAcerto
    );
    expect(res1.ok).toBe(true);
    p = res1.partida;
    expect(p.jogadores.p2.pregos_cravados.length).toBe(1);
    expect(p.jogadores.p2.pregos_cravados[0].marcado_ea).toBe(true);
    const pv_antes = p.jogadores.p2.pv_atual;

    // Avança pro turno de Megumi
    p = avancarPartida(p);
    p = avancarAteAcaoPartida(p);
    expect(p.jogador_ativo).toBe('p2');
    const res2 = executarAcaoPartida(p, { tipo: 'passar' }, rngAcerto);
    expect(res2.ok).toBe(true);
    p = res2.partida;

    // Avança pro turno de Nobara
    p = avancarPartida(p);
    p = avancarAteAcaoPartida(p);
    expect(p.jogador_ativo).toBe('p1');

    // T3: Nobara usa Grampo
    const res3 = executarAcaoPartida(p, { tipo: 'grampo' }, rngAcerto);
    expect(res3.ok).toBe(true);
    p = res3.partida;
    expect(p.jogadores.p2.pregos_cravados.length).toBe(0);
    expect(p.jogadores.p2.pv_atual).toBeLessThan(pv_antes);
  });

  it('morte por Torcer: Gojo aplica Torcer, alvo morre em 3 rodadas', () => {
    let p = inicializarPartida(
      { id_partida: 'test-torcer', ficha_p1: gojo, ficha_p2: nobara },
      rngAcerto
    );
    expect(p.jogador_ativo).toBe('p1');

    // T1: Gojo usa Torcer
    const res1 = executarAcaoPartida(p, { tipo: 'usar_torcer' }, rngAcerto);
    expect(res1.ok).toBe(true);
    p = res1.partida;
    expect(p.jogadores.p2.status_torcer?.estado).toBe('ATIVO');
    expect(p.jogadores.p2.status_torcer?.rodadas_ate_morte_restantes).toBe(3);

    // 5 avanços: T1→T2 (tick 1), T2→T3, T3→T4 (tick 2), T4→T5, T5→T6 (tick 3 → MORTO)
    for (let i = 0; i < 5; i++) {
      p = avancarPartida(p);
      if (p.encerrada) break;
      p = avancarAteAcaoPartida(p);
      if (p.encerrada) break;
      const res = executarAcaoPartida(p, { tipo: 'passar' }, rngAcerto);
      if (res.ok) p = res.partida;
    }

    expect(p.encerrada).toBe(true);
    expect(p.vencedor).toBe('p1');
  });
});

describe('partida — congelamento pós-vitória', () => {
  it('executarAcaoPartida após encerrada retorna ok=false', () => {
    const { estado } = duelar(yuji, nanami);
    expect(estado.encerrada).toBe(true);

    const res = executarAcaoPartida(
      estado,
      { tipo: 'ataque_basico' },
      rngAcerto
    );
    expect(res.ok).toBe(false);
    expect(res.motivo).toBe('partida_encerrada');
  });

  it('avancarPartida após encerrada retorna estado inalterado', () => {
    const { estado } = duelar(yuji, nanami);
    expect(estado.encerrada).toBe(true);

    const p2 = avancarPartida(estado);
    expect(p2).toBe(estado);
  });

  it('avancarAteAcaoPartida após encerrada retorna estado inalterado', () => {
    const { estado } = duelar(yuji, nanami);
    expect(estado.encerrada).toBe(true);

    const p2 = avancarAteAcaoPartida(estado);
    expect(p2).toBe(estado);
  });

  it('verificarTermino é idempotente em partida encerrada', () => {
    const { estado } = duelar(yuji, nanami);
    const p2 = verificarTermino(estado);
    expect(p2).toBe(estado);
    expect(p2.encerrada).toBe(true);
  });

  it('getVencedor retorna o vencedor após encerrada', () => {
    const { estado } = duelar(yuji, nanami);
    const v = getVencedor(estado);
    expect(v).not.toBeNull();
    expect(['p1', 'p2']).toContain(v!);
    expect(partidaEncerrada(estado)).toBe(true);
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