#!/usr/bin/env bash
# task-40-write.sh — cria src/components/ArenaCombate.tsx
set -euo pipefail

echo "==> task-40-write: components/ArenaCombate.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/ArenaCombate.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Arena de Combate 1v1 — Jujutsu Cards (task 40).
 *
 * Fluxo:
 *   1. Pré-batalha: 2 seletores + CardPersonagem de preview + "Iniciar Batalha"
 *   2. Batalha: 2 PainelJogador + barra de ações + log com auto-scroll
 *   3. Cada ação do jogador ativo → executarAcaoPartida (fase continua 'acao')
 *   4. "Encerrar Turno" → avancarPartida + avancarAteAcaoPartida → próximo jogador
 *   5. Termina quando partida.encerrada (banner de vitória)
 *
 * Deck: construído das 16 técnicas de arte marcial (rules-global); cópia pros 2.
 * Cartas usadas são consumidas do hand → pilha_descarte (complemento ao acao.ts).
 * Switch EA: toggle recomputa stats + pv_max/ea_max com pct preservado.
 * Mão do oponente é oculta (hot-seat).
 */

import { useEffect, useMemo, useRef, useState } from 'react';
import type { CSSProperties, ComponentProps } from 'react';
import PainelJogador from './PainelJogador';
import CardPersonagem from './CardPersonagem';
import {
  inicializarPartida,
  executarAcaoPartida,
  avancarPartida,
  avancarAteAcaoPartida,
} from '../engine/partida';
import {
  aplicarSwitch,
  type Personagem as PersonagemSwitch,
} from '../engine/switchEa';
import { getFicha, getTodasFichas, getRulesGlobal } from '../data/loader';
import {
  podeAtivar as pactoPodeAtivar,
  type PersonagemPacto,
} from '../engine/pactoVinculativo';
import type {
  IdJogador,
  JogadorEstado,
  PartidaEstado,
  IntencaoAcao,
  PersonagemBase,
} from '../types/game';
import type { Carta } from '../engine/deck';

// ============================================================
// Constantes visuais
// ============================================================

const C = {
  bg: '#0f0f17',
  bg2: '#16161f',
  bg3: '#1e1e2c',
  border: '#2a2a3a',
  text: '#e8e8f0',
  dim: '#8a8a9a',
  accent: '#7c3aed',
  amber: '#f59e0b',
  green: '#22c55e',
  red: '#ef4444',
  cyan: '#22d3ee',
  purple: '#a855f7',
} as const;

const S: Record<string, CSSProperties> = {
  arena: {
    color: C.text,
    fontFamily: 'system-ui, sans-serif',
    display: 'flex',
    flexDirection: 'column',
    gap: '1rem',
  },
  header: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'center',
    gap: '1rem',
    flexWrap: 'wrap',
  },
  titulo: {
    margin: 0,
    fontSize: '1.25rem',
    fontWeight: 700,
  },
  subtitulo: {
    fontSize: '0.85rem',
    color: C.dim,
  },
  bannerVitoria: {
    background: 'rgba(34, 197, 94, 0.2)',
    border: `1px solid ${C.green}`,
    color: C.green,
    padding: '0.75rem 1rem',
    borderRadius: 8,
    fontWeight: 700,
    textAlign: 'center',
    fontSize: '1.1rem',
  },
  seletores: {
    display: 'grid',
    gridTemplateColumns: '1fr 1fr',
    gap: '1.5rem',
    marginBottom: '1rem',
  },
  seletor: {
    display: 'flex',
    flexDirection: 'column',
    gap: '0.5rem',
  },
  label: {
    fontSize: '0.85rem',
    color: C.dim,
    fontWeight: 600,
  },
  select: {
    background: C.bg3,
    color: C.text,
    border: `1px solid ${C.border}`,
    borderRadius: 6,
    padding: '0.4rem 0.75rem',
    fontSize: '0.9rem',
    cursor: 'pointer',
  },
  botaoPrimario: {
    background: C.accent,
    color: '#fff',
    border: `1px solid ${C.accent}`,
    borderRadius: 8,
    padding: '0.6rem 1.2rem',
    cursor: 'pointer',
    fontSize: '0.9rem',
    fontWeight: 700,
  },
  botaoSecundario: {
    background: 'transparent',
    color: C.text,
    border: `1px solid ${C.border}`,
    borderRadius: 8,
    padding: '0.5rem 0.9rem',
    cursor: 'pointer',
    fontSize: '0.85rem',
    fontWeight: 600,
  },
  botaoPerigo: {
    background: 'transparent',
    color: C.red,
    border: `1px solid ${C.red}`,
    borderRadius: 8,
    padding: '0.5rem 0.9rem',
    cursor: 'pointer',
    fontSize: '0.85rem',
    fontWeight: 600,
  },
  paineisGrid: {
    display: 'grid',
    gridTemplateColumns: '1fr 1fr',
    gap: '1rem',
  },
  barraAcoes: {
    display: 'flex',
    gap: '0.5rem',
    flexWrap: 'wrap',
    padding: '0.75rem',
    background: C.bg2,
    border: `1px solid ${C.border}`,
    borderRadius: 10,
  },
  logWrap: {
    background: C.bg2,
    border: `1px solid ${C.border}`,
    borderRadius: 10,
    padding: '0.75rem',
    height: 280,
    overflowY: 'auto',
    fontFamily: 'ui-monospace, "SF Mono", Menlo, monospace',
    fontSize: '0.78rem',
    lineHeight: 1.5,
  },
  logEntrada: {
    padding: '0.15rem 0',
    borderBottom: `1px solid ${C.border}`,
  },
  placeholder: {
    background: C.bg2,
    border: `1px dashed ${C.border}`,
    borderRadius: 10,
    padding: '1.5rem',
    textAlign: 'center',
    color: C.dim,
  },
};

// ============================================================
// Cores do log por tipo de evento
// ============================================================

function corLog(tipo: string): string {
  switch (tipo) {
    case 'dano': return C.red;
    case 'cura': return C.green;
    case 'ea_gasto': return C.purple;
    case 'ea_ganho': return C.cyan;
    case 'vitoria': return C.green;
    case 'torcer': return C.amber;
    case 'barreira': return C.purple;
    case 'pacto': return C.purple;
    case 'prego': return C.cyan;
    case 'inicio_turno':
    case 'inicio_partida':
      return C.accent;
    case 'fim_turno': return C.dim;
    default: return C.text;
  }
}

// ============================================================
// Deck: 16 técnicas de arte marcial → Carta[]
// ============================================================

function buildArteMarcialDeck(): Carta[] {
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

// ============================================================
// Adapter: PersonagemBase → CardPersonagem prop
// ============================================================

type PersonagemCardProp = ComponentProps<typeof CardPersonagem>['personagem'];

function fichaParaCardPersonagem(
  ficha: PersonagemBase
): PersonagemCardProp {
  return ficha as unknown as PersonagemCardProp;
}

// ============================================================
// Adapter: JogadorEstado → PersonagemPacto
// ============================================================

function jogadorParaPacto(j: JogadorEstado): PersonagemPacto {
  return {
    id: j.ficha.id,
    name: j.ficha.name,
    schema_slots: {
      '2_categoria_taxonomica': j.ficha.schema_slots['2_categoria_taxonomica'],
    },
    skills: j.ficha.skills.map((s) => ({ id: s.id })),
    pacto_vinculativo_usado: j.pacto_usado,
    pacto_vinculativo_ativo: j.pacto_ativo,
    pacto_vinculativo_permanente: j.pacto_permanente,
  };
}

// ============================================================
// Componente
// ============================================================

export default function ArenaCombate() {
  const fichas = useMemo(() => getTodasFichas(), []);
  const [p1Id, setP1Id] = useState('');
  const [p2Id, setP2Id] = useState('');
  const [partida, setPartida] = useState<PartidaEstado | null>(null);
  const logRef = useRef<HTMLDivElement>(null);

  // Auto-seleciona primeiros personagens
  useEffect(() => {
    if (fichas.length >= 2 && !p1Id && !p2Id) {
      setP1Id(fichas[0].id);
      setP2Id(fichas[1].id);
    }
  }, [fichas, p1Id, p2Id]);

  // Auto-scroll do log
  useEffect(() => {
    if (logRef.current) {
      logRef.current.scrollTop = logRef.current.scrollHeight;
    }
  }, [partida?.log_combate.length]);

  // ------------------------------------------------------------
  // Handlers
  // ------------------------------------------------------------

  function iniciarBatalha() {
    if (!p1Id || !p2Id) return;
    if (p1Id === p2Id) {
      console.warn('[Arena] Escolha dois personagens diferentes');
      return;
    }
    try {
      const ficha1 = getFicha(p1Id);
      const ficha2 = getFicha(p2Id);
      const deck = buildArteMarcialDeck();
      const p = inicializarPartida({
        id_partida: `partida-${Date.now()}`,
        ficha_p1: ficha1,
        ficha_p2: ficha2,
        deck_p1: deck,
        deck_p2: deck,
      });
      setPartida(p);
    } catch (e) {
      console.warn('[Arena] Falha ao iniciar:', e);
    }
  }

  function agir(intencao: IntencaoAcao) {
    if (!partida || partida.encerrada) return;
    const res = executarAcaoPartida(partida, intencao);
    if (!res.ok) {
      console.warn('[Arena] Ação bloqueada:', res.motivo);
      return;
    }
    setPartida(res.partida);
  }

  function usarCarta(id: IdJogador, cartaId: string) {
    if (!partida || partida.encerrada) return;
    if (partida.jogador_ativo !== id) return;
    const res = executarAcaoPartida(partida, {
      tipo: 'arte_marcial',
      carta_id: cartaId,
    });
    if (!res.ok) {
      console.warn('[Arena] Carta bloqueada:', res.motivo);
      return;
    }
    // Consome a carta (remove da mão → pilha_descarte)
    const jogador = res.partida.jogadores[id];
    const carta_usada = jogador.cartas_mao.find((c) => c.id === cartaId);
    if (carta_usada) {
      const novo_jogador: JogadorEstado = {
        ...jogador,
        cartas_mao: jogador.cartas_mao.filter((c) => c.id !== cartaId),
        pilha_descarte: [...jogador.pilha_descarte, carta_usada],
      };
      setPartida({
        ...res.partida,
        jogadores: { ...res.partida.jogadores, [id]: novo_jogador },
      });
    } else {
      setPartida(res.partida);
    }
  }

  function encerrarTurno() {
    if (!partida || partida.encerrada) return;
    let p = avancarPartida(partida); // acao → resolucao
    p = avancarAteAcaoPartida(p); // resolucao → ... → acao (next player)
    setPartida(p);
  }

  function toggleSwitch(id: IdJogador) {
    if (!partida || partida.encerrada) return;
    if (partida.jogador_ativo !== id) return;
    const j = partida.jogadores[id];
    const ficha_switch = {
      id: j.ficha.id,
      name: j.ficha.name,
      schema_slots: {
        '1_grau': j.ficha.schema_slots['1_grau'],
        '3_pv_base': j.ficha.schema_slots['3_pv_base'],
        '4_ea_base': j.ficha.schema_slots['4_ea_base'],
        '5_def_base': j.ficha.schema_slots['5_def_base'],
        '6_atk_base': j.ficha.schema_slots['6_atk_base'],
        '11_estado_ea_switch': j.ficha.schema_slots['11_estado_ea_switch'],
      },
      nivel_barreira: j.ficha.nivel_barreira,
      skills: j.ficha.skills.map((s) => ({ id: s.id })),
    } as unknown as PersonagemSwitch;

    const novo_estado = j.estado_foguinho === 'ON' ? 'OFF' : 'ON';
    const res = aplicarSwitch(ficha_switch, novo_estado);

    // Preserva percentual de pv/ea ao trocar o max
    const pv_pct = j.pv_max > 0 ? j.pv_atual / j.pv_max : 0;
    const ea_pct = j.ea_max > 0 ? j.ea_atual / j.ea_max : 0;
    const novo_pv_max = res.stats_efetivos.pv_base;
    const novo_ea_max = res.stats_efetivos.ea_base;
    const novo_pv_atual = Math.max(
      0,
      Math.min(novo_pv_max, pv_pct * novo_pv_max)
    );
    const novo_ea_atual = Math.max(
      0,
      Math.min(novo_ea_max, ea_pct * novo_ea_max)
    );

    setPartida({
      ...partida,
      jogadores: {
        ...partida.jogadores,
        [id]: {
          ...j,
          estado_foguinho: novo_estado,
          stats_efetivos: res.stats_efetivos,
          mugen_ativo: res.mugen_ativo,
          custo_ea_mult: res.custo_ea_mult,
          pv_max: novo_pv_max,
          ea_max: novo_ea_max,
          pv_atual: novo_pv_atual,
          ea_atual: novo_ea_atual,
        },
      },
    });
  }

  function ativarPacto(id: IdJogador) {
    if (!partida || partida.encerrada) return;
    if (partida.jogador_ativo !== id) return;
    agir({ tipo: 'ativar_pacto', alvo_id: id });
  }

  function novaBatalha() {
    setPartida(null);
  }

  // ------------------------------------------------------------
  // Pré-batalha
  // ------------------------------------------------------------

  if (!partida) {
    const f1 = p1Id ? getFicha(p1Id) : null;
    const f2 = p2Id ? getFicha(p2Id) : null;

    return (
      <div style={S.arena}>
        <header style={S.header}>
          <h2 style={S.titulo}>Arena de Combate 1v1</h2>
          <span style={S.subtitulo}>Escolha os duelistas e inicie a batalha</span>
        </header>

        <div style={S.seletores}>
          <div style={S.seletor}>
            <label style={S.label}>Jogador 1 (p1)</label>
            <select
              value={p1Id}
              onChange={(e) => setP1Id(e.target.value)}
              style={S.select}
            >
              {fichas.map((f) => (
                <option key={f.id} value={f.id}>
                  {f.name} — {f.schema_slots['1_grau']}
                </option>
              ))}
            </select>
            {f1 && <CardPersonagem personagem={fichaParaCardPersonagem(f1)} />}
          </div>

          <div style={S.seletor}>
            <label style={S.label}>Jogador 2 (p2)</label>
            <select
              value={p2Id}
              onChange={(e) => setP2Id(e.target.value)}
              style={S.select}
            >
              {fichas.map((f) => (
                <option key={f.id} value={f.id}>
                  {f.name} — {f.schema_slots['1_grau']}
                </option>
              ))}
            </select>
            {f2 && <CardPersonagem personagem={fichaParaCardPersonagem(f2)} />}
          </div>
        </div>

        <div style={{ display: 'flex', gap: '0.75rem', justifyContent: 'center' }}>
          <button
            type="button"
            style={S.botaoPrimario}
            onClick={iniciarBatalha}
            disabled={!p1Id || !p2Id || p1Id === p2Id}
          >
            Iniciar Batalha
          </button>
        </div>

        {p1Id === p2Id && p1Id && (
          <div style={S.placeholder}>
            ⚠ Escolha dois personagens diferentes (Yuji vs Yuji não é permitido).
          </div>
        )}
      </div>
    );
  }

  // ------------------------------------------------------------
  // Batalha em andamento
  // ------------------------------------------------------------

  const p1 = partida.jogadores.p1;
  const p2 = partida.jogadores.p2;
  const ativo = partida.jogador_ativo;
  const ativo_j = partida.jogadores[ativo];
  const encerrada = partida.encerrada;
  const vencedor = partida.vencedor;

  // Mão do oponente oculta (hot-seat)
  const p1_painel: JogadorEstado =
    ativo === 'p1' ? p1 : { ...p1, cartas_mao: [] };
  const p2_painel: JogadorEstado =
    ativo === 'p2' ? p2 : { ...p2, cartas_mao: [] };

  // Skills do personagem ativo
  const skills = ativo_j.ficha.skills.map((s) => s.id);
  const tem_prego = skills.includes('atirar-prego');
  const tem_grampo = skills.includes('grampo');
  const tem_boneco = skills.includes('boneco-de-palha');
  const tem_torcer = skills.includes('azul-torcer');

  // Pacto
  const pode_pacto = pactoPodeAtivar(jogadorParaPacto(ativo_j));

  return (
    <div style={S.arena}>
      <header style={S.header}>
        <div>
          <h2 style={S.titulo}>Arena de Combate 1v1</h2>
          <div style={S.subtitulo}>
            Turno {partida.turno_atual} — vez de {ativo_j.ficha.name}
          </div>
        </div>
        <button
          type="button"
          onClick={novaBatalha}
          style={S.botaoSecundario}
        >
          Nova Batalha
        </button>
      </header>

      {encerrada && vencedor && (
        <div style={S.bannerVitoria}>
          🏆 {partida.jogadores[vencedor].ficha.name} venceu!
        </div>
      )}

      {/* 2 painéis espelhados */}
      <div style={S.paineisGrid}>
        <PainelJogador
          jogador={p1_painel}
          ehAtivo={ativo === 'p1'}
          onToggleSwitch={
            ativo === 'p1' && !encerrada ? () => toggleSwitch('p1') : undefined
          }
          onAtivarPacto={
            ativo === 'p1' && !encerrada ? () => ativarPacto('p1') : undefined
          }
          onUsarCarta={
            ativo === 'p1' && !encerrada
              ? (id) => usarCarta('p1', id)
              : undefined
          }
        />
        <PainelJogador
          jogador={p2_painel}
          ehAtivo={ativo === 'p2'}
          onToggleSwitch={
            ativo === 'p2' && !encerrada ? () => toggleSwitch('p2') : undefined
          }
          onAtivarPacto={
            ativo === 'p2' && !encerrada ? () => ativarPacto('p2') : undefined
          }
          onUsarCarta={
            ativo === 'p2' && !encerrada
              ? (id) => usarCarta('p2', id)
              : undefined
          }
        />
      </div>

      {/* Barra de ações (só quando a partida está ativa) */}
      {!encerrada && (
        <div style={S.barraAcoes}>
          <button
            type="button"
            style={S.botaoSecundario}
            onClick={() => agir({ tipo: 'ataque_basico' })}
          >
            ⚔ Atacar
          </button>

          <button
            type="button"
            style={S.botaoSecundario}
            onClick={() => agir({ tipo: 'usar_barreira' })}
          >
            🛡 Barreira
          </button>

          {tem_prego && (
            <>
              <button
                type="button"
                style={S.botaoSecundario}
                onClick={() =>
                  agir({ tipo: 'atirar_prego', parametros: { com_ea: true } })
                }
              >
                📌 Atirar Prego (EA)
              </button>
              <button
                type="button"
                style={S.botaoSecundario}
                onClick={() =>
                  agir({ tipo: 'atirar_prego', parametros: { com_ea: false } })
                }
              >
                📌 Atirar Prego (sem EA)
              </button>
            </>
          )}

          {tem_grampo && (
            <button
              type="button"
              style={S.botaoSecundario}
              onClick={() => agir({ tipo: 'grampo' })}
            >
              💥 Grampo
            </button>
          )}

          {tem_boneco && (
            <button
              type="button"
              style={S.botaoSecundario}
              onClick={() =>
                agir({
                  tipo: 'boneco_de_palha',
                  parametros: { alcance: 'media' },
                })
              }
            >
              🎎 Boneco de Palha
            </button>
          )}

          {tem_torcer && (
            <button
              type="button"
              style={S.botaoSecundario}
              onClick={() => agir({ tipo: 'usar_torcer' })}
            >
              🌀 Azul — Torcer
            </button>
          )}

          {pode_pacto && (
            <button
              type="button"
              style={S.botaoSecundario}
              onClick={() => agir({ tipo: 'ativar_pacto' })}
            >
              ✦ Ativar Pacto
            </button>
          )}

          <button
            type="button"
            style={S.botaoPrimario}
            onClick={encerrarTurno}
          >
            Encerrar Turno ▶
          </button>
        </div>
      )}

      {/* Feed de log */}
      <div ref={logRef} style={S.logWrap}>
        {partida.log_combate.length === 0 ? (
          <div style={{ color: C.dim }}>Sem eventos ainda.</div>
        ) : (
          partida.log_combate.map((entry, i) => (
            <div
              key={i}
              style={{
                ...S.logEntrada,
                color: corLog(entry.tipo),
              }}
            >
              <span style={{ color: C.dim }}>
                T{entry.turno} [{entry.fase}]{' '}
              </span>
              {entry.autor && (
                <span style={{ fontWeight: 700 }}>{entry.autor} → </span>
              )}
              {entry.mensagem}
            </div>
          ))
        )}
      </div>
    </div>
  );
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