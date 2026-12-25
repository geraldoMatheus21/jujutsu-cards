#!/usr/bin/env bash
# task-34-write.sh — cria src/engine/turno.ts
set -euo pipefail

echo "==> task-34-write: engine/turno.ts"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/engine/turno.ts"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Máquina de fases do turno — Jujutsu Cards (task 34).
 *
 * 5 fases (FASES_ORDEM em types/game.ts):
 *   1. inicio    — torcer tick, decremento de status, checagem Mugen
 *   2. compra    — compra via deck.ts (respeita limite de mão)
 *   3. acao      — janela do jogador (pausa; task 35 resolve intenções)
 *   4. resolucao — efeitos contínuos de condição, checagem de morte
 *   5. fim       — descarte de excedente, troca de jogador ativo
 *
 * Funções puras: recebem PartidaEstado, retornam novo PartidaEstado.
 * Nenhuma muta a entrada. Logs vão pro `log_combate` (task 33).
 *
 * Convenção: cada `processarFase*` processa a fase E seta `fase_atual`.
 * `avancarFase` faz o dispatch: dada `fase_atual`, chama o processor
 * da próxima fase (ou só troca `fase_atual` quando a próxima é `acao`).
 */

import type {
  IdJogador,
  JogadorEstado,
  LogEntry,
  PartidaEstado,
} from '../types/game';
import rulesGlobal from '../../data/config/rules-global.json';
import { avancarRodada } from './torcer';
import { distribuirTurno } from './deck';

// ============================================================
// Constantes e helpers
// ============================================================

export const LIMITE_MAO_PADRAO = 5;

function getLimiteMao(): number {
  const r = (rulesGlobal as any)?.cartas?.limite_mao;
  return typeof r === 'number' ? r : LIMITE_MAO_PADRAO;
}

function isGojoComMugen(j: JogadorEstado): boolean {
  return j.ficha.skills.some((s) => s.id === 'mugen');
}

function logAdicionar(partida: PartidaEstado, entry: LogEntry): PartidaEstado {
  return { ...partida, log_combate: [...partida.log_combate, entry] };
}

function logLista(partida: PartidaEstado, entries: LogEntry[]): PartidaEstado {
  return { ...partida, log_combate: [...partida.log_combate, ...entries] };
}

function updateJogador(
  partida: PartidaEstado,
  id: IdJogador,
  fn: (j: JogadorEstado) => JogadorEstado
): PartidaEstado {
  const atual = partida.jogadores[id];
  const novo = fn(atual);
  if (novo === atual) return partida;
  return {
    ...partida,
    jogadores: { ...partida.jogadores, [id]: novo },
  };
}

// ============================================================
// Fase 1 — Início de turno
// ============================================================

/**
 * Processa o início do turno do jogador ativo:
 *   - Torcer: avança 1 rodada; se MORTO, marca vencedor = oponente
 *   - Decrementa `duracao_restante` de cada `status_ativos` (remove expirados)
 *   - Mugen consistency check (Gojo): sincroniza `mugen_ativo`/`custo_ea_mult`
 *     com `estado_foguinho` (defensivo — aplicarSwitch já faz isso, mas se
 *     algo divergir, corrige e loga)
 *
 * TODO(shikigami/barreira maintenance): tipos ainda não têm shikigami ativo
 * e `Barreira` não tem custo de manutenção — nada a pagar por ora.
 */
export function processarFaseInicio(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  const jogador_id = partida.jogador_ativo;
  const jogador = partida.jogadores[jogador_id];
  const logs: LogEntry[] = [];

  // --- 1. Torcer tick ---
  let novo_jogador = jogador;
  if (
    novo_jogador.status_torcer &&
    novo_jogador.status_torcer.estado === 'ATIVO'
  ) {
    const atualizado = avancarRodada(novo_jogador.status_torcer);
    novo_jogador = { ...novo_jogador, status_torcer: atualizado };
    logs.push({
      turno: partida.turno_atual,
      fase: 'inicio',
      tipo: 'torcer',
      mensagem: `Torcer avança — rodadas até morte: ${atualizado.rodadas_ate_morte_restantes}`,
      autor: jogador_id,
      alvo: jogador_id,
      payload: {
        estado: atualizado.estado,
        rodadas_restantes: atualizado.rodadas_ate_morte_restantes,
      },
    });
  }

  // --- 2. Decrementar status_ativos ---
  const status_ativos_novos = novo_jogador.status_ativos
    .map((st) => ({ ...st, duracao_restante: st.duracao_restante - 1 }))
    .filter((st) => st.duracao_restante > 0);
  if (status_ativos_novos.length !== novo_jogador.status_ativos.length) {
    const removidos = novo_jogador.status_ativos.length - status_ativos_novos.length;
    logs.push({
      turno: partida.turno_atual,
      fase: 'inicio',
      tipo: 'status',
      mensagem: `${removidos} status expiraram`,
      autor: jogador_id,
    });
  }
  novo_jogador = { ...novo_jogador, status_ativos: status_ativos_novos };

  // --- 3. Mugen consistency (Gojo) ---
  if (isGojoComMugen(novo_jogador)) {
    const multEsperado = (rulesGlobal as any)?.formulas?.mugen?.reducao_custo_global;
    const reducao = typeof multEsperado === 'number' ? multEsperado : 0.40;
    if (novo_jogador.estado_foguinho === 'ON' && !novo_jogador.mugen_ativo) {
      novo_jogador = {
        ...novo_jogador,
        mugen_ativo: true,
        custo_ea_mult: 1 - reducao,
      };
      logs.push({
        turno: partida.turno_atual,
        fase: 'inicio',
        tipo: 'status',
        mensagem: 'Mugen sincronizado (auto com switch ON)',
        autor: jogador_id,
      });
    } else if (novo_jogador.estado_foguinho === 'OFF' && novo_jogador.mugen_ativo) {
      novo_jogador = {
        ...novo_jogador,
        mugen_ativo: false,
        custo_ea_mult: 1,
      };
      logs.push({
        turno: partida.turno_atual,
        fase: 'inicio',
        tipo: 'status',
        mensagem: 'Mugen desligado (switch OFF)',
        autor: jogador_id,
      });
    }
  }

  // --- 4. Verificar morte por torcer ---
  let vencedor: IdJogador | null = partida.vencedor;
  let encerrada = partida.encerrada;
  if (novo_jogador.status_torcer?.estado === 'MORTO') {
    vencedor = partida.oponente;
    encerrada = true;
    logs.push({
      turno: partida.turno_atual,
      fase: 'inicio',
      tipo: 'vitoria',
      mensagem: `${novo_jogador.ficha.name} morreu pelo Azul — Torcer. ${partida.jogadores[partida.oponente].ficha.name} venceu.`,
      autor: jogador_id,
      payload: { vencedor: partida.oponente },
    });
  }

  // --- 5. Montar estado final ---
  let nova_partida: PartidaEstado = {
    ...partida,
    jogadores: { ...partida.jogadores, [jogador_id]: novo_jogador },
    fase_atual: 'inicio',
    vencedor,
    encerrada,
  };
  nova_partida = logLista(nova_partida, logs);
  nova_partida = logAdicionar(nova_partida, {
    turno: nova_partida.turno_atual,
    fase: 'inicio',
    tipo: 'inicio_turno',
    mensagem: `Início do turno ${nova_partida.turno_atual} — ${jogador.ficha.name}`,
    autor: jogador_id,
  });

  return nova_partida;
}

// ============================================================
// Fase 2 — Compra e distribuição
// ============================================================

/**
 * Compra cartas usando `distribuirTurno` (3 golpes + 1 outro, via rules-global).
 * Respeita `limite_mao` — se a mão não tem espaço para todas, o excedente
 * volta pra `pilha_compra` (não descarta aqui; descarte é em `fim`).
 */
export function processarFaseCompra(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  const jogador_id = partida.jogador_ativo;
  const jogador = partida.jogadores[jogador_id];
  const limite = getLimiteMao();
  const espaco = Math.max(0, limite - jogador.cartas_mao.length);

  if (espaco === 0) {
    return logAdicionar(
      { ...partida, fase_atual: 'compra' },
      {
        turno: partida.turno_atual,
        fase: 'compra',
        tipo: 'compra',
        mensagem: `Mão cheia (${limite}) — nenhuma carta comprada`,
        autor: jogador_id,
      }
    );
  }

  const { golpes, outros, pool_restante } = distribuirTurno(jogador.pilha_compra);
  const todas_compradas = [...golpes, ...outros];
  const compradas_ok = todas_compradas.slice(0, espaco);
  const sobra = todas_compradas.slice(espaco);

  const novo_jogador: JogadorEstado = {
    ...jogador,
    cartas_mao: [...jogador.cartas_mao, ...compradas_ok],
    pilha_compra: [...pool_restante, ...sobra],
  };

  return logAdicionar(
    {
      ...partida,
      jogadores: { ...partida.jogadores, [jogador_id]: novo_jogador },
      fase_atual: 'compra',
    },
    {
      turno: partida.turno_atual,
      fase: 'compra',
      tipo: 'compra',
      mensagem: `Comprou ${compradas_ok.length} cartas (${golpes.length} golpes, ${outros.length} outros)`,
      autor: jogador_id,
      payload: {
        compradas: compradas_ok.length,
        golpes: golpes.length,
        outros: outros.length,
      },
    }
  );
}

// ============================================================
// Fase 4 — Resolução de efeitos contínuos
// ============================================================

/**
 * Aplica efeitos contínuos:
 *   - status_globais: `dreno_ea_por_turno` subtrai de ambos os jogadores
 *   - decrementa `duracao_restante` de cada status_global (remove expirados)
 *   - checagem defensiva de MORTO (o tick foi em `inicio`; aqui só fecha)
 */
export function processarFaseResolucao(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  const logs: LogEntry[] = [];
  let jogadores = { ...partida.jogadores };

  // --- Efeitos globais ---
  for (const status of partida.status_globais) {
    if (typeof status.dreno_ea_por_turno === 'number') {
      const dren = status.dreno_ea_por_turno;
      for (const id of ['p1', 'p2'] as IdJogador[]) {
        const j = jogadores[id];
        const novo_ea = Math.max(0, j.ea_atual - dren);
        jogadores = { ...jogadores, [id]: { ...j, ea_atual: novo_ea } };
      }
      logs.push({
        turno: partida.turno_atual,
        fase: 'resolucao',
        tipo: 'ea_gasto',
        mensagem: `Dreno de EA (${status.nome}): -${dren} para ambos`,
        payload: { dren: dren },
      });
    }
  }

  // --- Decrementar duração global ---
  const globais_novos = partida.status_globais
    .map((st) => ({ ...st, duracao_restante: st.duracao_restante - 1 }))
    .filter((st) => st.duracao_restante > 0);

  // --- Checagem de morte (defensiva) ---
  let vencedor: IdJogador | null = partida.vencedor;
  let encerrada = partida.encerrada;
  if (!encerrada) {
    for (const id of ['p1', 'p2'] as IdJogador[]) {
      if (jogadores[id].status_torcer?.estado === 'MORTO') {
        vencedor = id === 'p1' ? 'p2' : 'p1';
        encerrada = true;
        logs.push({
          turno: partida.turno_atual,
          fase: 'resolucao',
          tipo: 'vitoria',
          mensagem: `${jogadores[id].ficha.name} morreu. ${jogadores[vencedor].ficha.name} venceu.`,
          payload: { vencedor },
        });
        break;
      }
    }
  }

  let nova_partida: PartidaEstado = {
    ...partida,
    jogadores,
    status_globais: globais_novos,
    fase_atual: 'resolucao',
    vencedor,
    encerrada,
  };
  nova_partida = logLista(nova_partida, logs);

  return nova_partida;
}

// ============================================================
// Fase 5 — Fim de turno
// ============================================================

/**
 * Descarta o excedente da mão (acima de `limite_mao`), move pra
 * `pilha_descarte`. Não troca de jogador — isso é `processarNovoTurno`.
 */
export function processarFaseFim(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  const jogador_id = partida.jogador_ativo;
  const jogador = partida.jogadores[jogador_id];
  const limite = getLimiteMao();
  const logs: LogEntry[] = [];

  let novo_jogador = jogador;
  if (jogador.cartas_mao.length > limite) {
    const excesso = jogador.cartas_mao.slice(limite);
    novo_jogador = {
      ...jogador,
      cartas_mao: jogador.cartas_mao.slice(0, limite),
      pilha_descarte: [...jogador.pilha_descarte, ...excesso],
    };
    logs.push({
      turno: partida.turno_atual,
      fase: 'fim',
      tipo: 'fim_turno',
      mensagem: `Descartou ${excesso.length} cartas em excesso`,
      autor: jogador_id,
      payload: { descartadas: excesso.length },
    });
  }

  let nova_partida: PartidaEstado = {
    ...partida,
    jogadores: { ...partida.jogadores, [jogador_id]: novo_jogador },
    fase_atual: 'fim',
  };
  nova_partida = logLista(nova_partida, logs);
  nova_partida = logAdicionar(nova_partida, {
    turno: nova_partida.turno_atual,
    fase: 'fim',
    tipo: 'fim_turno',
    mensagem: `Fim do turno ${nova_partida.turno_atual} — ${jogador.ficha.name}`,
    autor: jogador_id,
  });

  return nova_partida;
}

// ============================================================
// Transição de turno (chamada por avancarFase a partir de 'fim')
// ============================================================

/**
 * Troca jogador ativo/oponente, incrementa turno, e chama
 * `processarFaseInicio` do próximo jogador. Usado por `avancarFase`
 * quando `fase_atual === 'fim'`.
 */
export function processarNovoTurno(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  const partida_swapped: PartidaEstado = {
    ...partida,
    jogador_ativo: partida.oponente,
    oponente: partida.jogador_ativo,
    turno_atual: partida.turno_atual + 1,
  };

  return processarFaseInicio(partida_swapped);
}

// ============================================================
// Dispatcher
// ============================================================

/**
 * Avança a partida para a próxima fase.
 *   inicio    → compra     (chama processarFaseCompra)
 *   compra    → acao       (só muda fase — aguarda jogador)
 *   acao      → resolucao  (chama processarFaseResolucao)
 *   resolucao → fim        (chama processarFaseFim)
 *   fim       → inicio     (chama processarNovoTurno → swap + inicio)
 *
 * Se `partida.encerrada`, retorna inalterado (congelamento pós-vitória).
 */
export function avancarFase(partida: PartidaEstado): PartidaEstado {
  if (partida.encerrada) return partida;

  switch (partida.fase_atual) {
    case 'inicio':
      return processarFaseCompra(partida);
    case 'compra':
      return { ...partida, fase_atual: 'acao' };
    case 'acao':
      return processarFaseResolucao(partida);
    case 'resolucao':
      return processarFaseFim(partida);
    case 'fim':
      return processarNovoTurno(partida);
  }
}

/**
 * Conveniência pra UI: avança até a próxima janela de ação (`acao`) ou
 * até a partida encerrar. Guard de 20 iterações evita loop se algo travar.
 */
export function avancarAteAcao(partida: PartidaEstado): PartidaEstado {
  let p = partida;
  let guard = 0;
  while (p.fase_atual !== 'acao' && !p.encerrada && guard < 20) {
    p = avancarFase(p);
    guard++;
  }
  return p;
}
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