#!/usr/bin/env bash
# task-39-write.sh — cria src/components/PainelJogador.tsx
set -euo pipefail

echo "==> task-39-write: components/PainelJogador.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/PainelJogador.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Painel de Controle e Status do Jogador — Jujutsu Cards (task 39).
 *
 * Componente "burro": recebe `JogadorEstado` (task 33) + callbacks.
 * Mostra:
 *   - Nome + grau + estado do switch EA (foguinho)
 *   - Barra de PV (verde → âmbar → vermelho conforme % de HP)
 *   - Barra de EA (gradiente ciano → roxo)
 *   - Barreira ativa como segmento translúcido sobre a barra de PV
 *   - Badges de status: nivel_barreira, pregos cravados, Torcer,
 *     pacto vinculativo ativo
 *   - Botões: toggle switch EA + ativar Pacto Vinculativo (one-time)
 *   - Cartas na mão em leque (CSS transform puro)
 *
 * Pacto: usa `podeAtivar` do engine/pactoVinculativo (task 25) para
 * decidir se o botão está habilitado. Label muda conforme estado.
 *
 * Sem decisões de jogo — só render + callbacks. Quem orquestra é o
 * ArenaCombate (task 40).
 */

import { type CSSProperties } from 'react';
import type { JogadorEstado, IdJogador } from '../types/game';
import type { Carta, CartaTipo } from '../engine/deck';
import {
  podeAtivar as pactoPodeAtivar,
  type PersonagemPacto,
} from '../engine/pactoVinculativo';
import rulesGlobal from '../../data/config/rules-global.json';

// ============================================================
// Props
// ============================================================

export interface PainelJogadorProps {
  jogador: JogadorEstado;
  /** Se true, destaca como "vez deste jogador". */
  ehAtivo?: boolean;
  onToggleSwitch?: () => void;
  onAtivarPacto?: () => void;
  onUsarCarta?: (cartaId: string) => void;
}

// ============================================================
// Paleta
// ============================================================

const C = {
  bg: '#16161f',
  bg2: '#1e1e2c',
  border: '#2a2a3a',
  text: '#e8e8f0',
  dim: '#8a8a9a',
  verde: '#22c55e',
  ambar: '#f59e0b',
  vermelho: '#ef4444',
  cyan: '#22d3ee',
  roxo: '#a855f7',
  cinza: '#6b7280',
} as const;

// ============================================================
// Helpers de cor
// ============================================================

function corPV(pct: number): string {
  if (pct > 0.6) return C.verde;
  if (pct > 0.3) return C.ambar;
  return C.vermelho;
}

function corBarreiraNivel(nivel: number): string {
  const cores = (rulesGlobal as any)?.cores?.nivel_barreira;
  const entry = cores?.[String(nivel)];
  return (entry?.cor as string) ?? C.cinza;
}

const COR_TIPO: Record<CartaTipo, string> = {
  arte_marcial: '#ef4444',
  esquiva: '#10b981',
  ferramenta: '#f59e0b',
  jujutsu: '#8b5cf6',
  reacao: '#06b6d4',
  condicao: '#ec4899',
  tecnica_inata: '#a855f7',
  reversao: '#22c55e',
  invocacao: '#6366f1',
  dominio: '#dc2626',
};

function corTipo(t: CartaTipo): string {
  return COR_TIPO[t] ?? C.cinza;
}

// ============================================================
// Adapter: JogadorEstado → PersonagemPacto (para podeAtivar)
// ============================================================

function toPersonagemPacto(j: JogadorEstado): PersonagemPacto {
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
// Estilos
// ============================================================

const S: Record<string, CSSProperties> = {
  painel: {
    background: C.bg,
    border: `1px solid ${C.border}`,
    borderRadius: 12,
    padding: '1rem',
    color: C.text,
    fontFamily: 'system-ui, sans-serif',
    minWidth: 320,
    maxWidth: 480,
    display: 'flex',
    flexDirection: 'column',
    gap: '0.75rem',
  },
  painelAtivo: {
    borderColor: C.roxo,
    boxShadow: `0 0 0 1px ${C.roxo}55`,
  },
  header: {
    display: 'flex',
    justifyContent: 'space-between',
    alignItems: 'baseline',
    gap: '0.5rem',
    flexWrap: 'wrap',
  },
  nome: {
    fontSize: '1.1rem',
    fontWeight: 700,
  },
  grau: {
    fontSize: '0.75rem',
    color: C.dim,
    background: C.bg2,
    padding: '0.15rem 0.5rem',
    borderRadius: 999,
  },
  barraWrap: {
    position: 'relative',
    height: 22,
    background: C.bg2,
    borderRadius: 6,
    overflow: 'hidden',
    border: `1px solid ${C.border}`,
  },
  barraFill: {
    position: 'absolute',
    left: 0,
    top: 0,
    bottom: 0,
    transition: 'width 0.35s ease',
  },
  barraBarreira: {
    position: 'absolute',
    right: 0,
    top: 0,
    bottom: 0,
    background: 'rgba(139, 92, 246, 0.55)',
    transition: 'width 0.35s ease',
  },
  barraTexto: {
    position: 'absolute',
    inset: 0,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    fontSize: '0.75rem',
    fontWeight: 700,
    textShadow: '0 1px 2px rgba(0,0,0,0.6)',
    color: '#fff',
  },
  barraLabel: {
    fontSize: '0.7rem',
    color: C.dim,
    marginBottom: '0.15rem',
  },
  badges: {
    display: 'flex',
    gap: '0.4rem',
    flexWrap: 'wrap',
  },
  badge: {
    fontSize: '0.7rem',
    padding: '0.15rem 0.5rem',
    borderRadius: 999,
    border: `1px solid ${C.border}`,
    background: C.bg2,
    fontWeight: 600,
  },
  acoes: {
    display: 'flex',
    gap: '0.5rem',
    flexWrap: 'wrap',
  },
  botao: {
    background: 'transparent',
    color: C.text,
    border: `1px solid ${C.border}`,
    borderRadius: 8,
    padding: '0.4rem 0.8rem',
    cursor: 'pointer',
    fontSize: '0.8rem',
    fontWeight: 600,
  },
  botaoOn: {
    background: '#111',
    color: '#fff',
    borderColor: C.ambar,
  },
  botaoPacto: {
    background: C.roxo,
    color: '#fff',
    border: `1px solid ${C.roxo}`,
    borderRadius: 8,
    padding: '0.4rem 0.8rem',
    cursor: 'pointer',
    fontSize: '0.8rem',
    fontWeight: 700,
  },
  botaoDisabled: {
    opacity: 0.45,
    cursor: 'not-allowed',
  },
  maoWrap: {
    position: 'relative',
    height: 150,
    perspective: 900,
    overflow: 'hidden',
  },
  carta: {
    position: 'absolute',
    bottom: 0,
    left: '50%',
    width: 90,
    height: 130,
    background: C.bg2,
    border: `1px solid ${C.border}`,
    borderRadius: 8,
    padding: '0.35rem',
    display: 'flex',
    flexDirection: 'column',
    justifyContent: 'space-between',
    cursor: 'pointer',
    transformOrigin: 'bottom center',
    boxShadow: '0 4px 12px rgba(0,0,0,0.5)',
    transition: 'transform 0.2s ease, box-shadow 0.2s ease',
  },
  cartaTipo: {
    fontSize: '0.55rem',
    fontWeight: 700,
    textTransform: 'uppercase',
    letterSpacing: '0.02em',
  },
  cartaNome: {
    fontSize: '0.7rem',
    fontWeight: 700,
    lineHeight: 1.1,
    color: C.text,
  },
  cartaRaridade: {
    fontSize: '0.6rem',
    color: C.dim,
    textAlign: 'right',
  },
  maoVazia: {
    textAlign: 'center',
    color: C.dim,
    fontSize: '0.8rem',
    fontStyle: 'italic',
    padding: '1rem 0',
  },
};

// ============================================================
// Componente
// ============================================================

export function PainelJogador({
  jogador,
  ehAtivo = false,
  onToggleSwitch,
  onAtivarPacto,
  onUsarCarta,
}: PainelJogadorProps) {
  // Percentuais
  const pv_pct = jogador.pv_max > 0 ? jogador.pv_atual / jogador.pv_max : 0;
  const ea_pct = jogador.ea_max > 0 ? jogador.ea_atual / jogador.ea_max : 0;
  const cor_pv = corPV(pv_pct);

  // Barreira (se ativa)
  const barreira = jogador.barreira;
  const barreira_pct =
    barreira && barreira.ativa && barreira.hp_max > 0
      ? barreira.hp_atual / barreira.hp_max
      : 0;

  // Pacto
  const pacto_p = toPersonagemPacto(jogador);
  const pode_pacto = pactoPodeAtivar(pacto_p);
  let pacto_label = 'Ativar Pacto';
  if (jogador.pacto_permanente) {
    pacto_label = 'Pacto permanente';
  } else if (jogador.pacto_ativo) {
    pacto_label = 'Pacto ativo';
  } else if (jogador.pacto_usado) {
    pacto_label = 'Pacto usado';
  }

  // Badges
  const tem_barreira = barreira && barreira.ativa;
  const tem_prego = jogador.pregos_cravados.length > 0;
  const prego_com_ea = jogador.pregos_cravados.filter((p) => p.marcado_ea).length;
  const tem_torcer = jogador.status_torcer !== null;

  return (
    <div
      style={{
        ...S.painel,
        ...(ehAtivo ? S.painelAtivo : {}),
      }}
    >
      {/* Header */}
      <div style={S.header}>
        <span style={S.nome}>{jogador.ficha.name}</span>
        <span style={S.grau}>{jogador.ficha.schema_slots['1_grau']}</span>
      </div>

      {/* PV */}
      <div>
        <div style={S.barraLabel}>PV</div>
        <div style={S.barraWrap}>
          <div
            style={{
              ...S.barraFill,
              width: `${Math.max(0, Math.min(100, pv_pct * 100))}%`,
              background: cor_pv,
            }}
          />
          {barreira_pct > 0 && (
            <div
              style={{
                ...S.barraBarreira,
                width: `${Math.max(0, Math.min(100, barreira_pct * 100))}%`,
              }}
              title={`Barreira: ${barreira!.hp_atual.toFixed(1)} / ${barreira!.hp_max.toFixed(1)}`}
            />
          )}
          <div style={S.barraTexto}>
            {jogador.pv_atual.toFixed(0)} / {jogador.pv_max.toFixed(0)}
            {barreira_pct > 0 && (
              <span style={{ marginLeft: 6, opacity: 0.8 }}>
                +🛡 {barreira!.hp_atual.toFixed(0)}
              </span>
            )}
          </div>
        </div>
      </div>

      {/* EA */}
      <div>
        <div style={S.barraLabel}>EA</div>
        <div style={S.barraWrap}>
          <div
            style={{
              ...S.barraFill,
              width: `${Math.max(0, Math.min(100, ea_pct * 100))}%`,
              background: `linear-gradient(90deg, ${C.cyan}, ${C.roxo})`,
            }}
          />
          <div style={S.barraTexto}>
            {jogador.ea_atual.toFixed(0)} / {jogador.ea_max.toFixed(0)}
          </div>
        </div>
      </div>

      {/* Badges de status */}
      <div style={S.badges}>
        {jogador.ficha.nivel_barreira > 0 && (
          <span
            style={{
              ...S.badge,
              background: corBarreiraNivel(jogador.ficha.nivel_barreira),
              color: '#fff',
              borderColor: 'transparent',
            }}
            title={`Nivel de barreira ${jogador.ficha.nivel_barreira}`}
          >
            Barreira {jogador.ficha.nivel_barreira}
          </span>
        )}

        {tem_barreira && (
          <span
            style={{
              ...S.badge,
              background: 'rgba(139, 92, 246, 0.25)',
              color: C.roxo,
              borderColor: C.roxo,
            }}
            title={`Barreira ativa — HP ${barreira!.hp_atual.toFixed(1)}, resistência ${barreira!.resistencia}`}
          >
            🛡 {barreira!.hp_atual.toFixed(0)}/{barreira!.hp_max.toFixed(0)}
          </span>
        )}

        {tem_prego && (
          <span
            style={{
              ...S.badge,
              background: prego_com_ea > 0 ? 'rgba(34, 197, 94, 0.2)' : C.bg2,
              color: prego_com_ea > 0 ? C.verde : C.dim,
              borderColor: prego_com_ea > 0 ? C.verde : C.border,
            }}
            title={`${jogador.pregos_cravados.length} prego(s) cravado(s) — ${prego_com_ea} com EA`}
          >
            📌 {jogador.pregos_cravados.length}
            {prego_com_ea > 0 && ` (${prego_com_ea} EA)`}
          </span>
        )}

        {tem_torcer && jogador.status_torcer && (
          <span
            style={{
              ...S.badge,
              background:
                jogador.status_torcer.estado === 'ATIVO'
                  ? 'rgba(245, 158, 11, 0.25)'
                  : jogador.status_torcer.estado === 'MORTO'
                    ? 'rgba(107, 114, 128, 0.4)'
                    : 'rgba(34, 197, 94, 0.25)',
              color:
                jogador.status_torcer.estado === 'ATIVO'
                  ? C.ambar
                  : jogador.status_torcer.estado === 'MORTO'
                    ? C.cinza
                    : C.verde,
              borderColor: 'transparent',
            }}
            title={`Azul — Torcer (${jogador.status_torcer.estado})`}
          >
            {jogador.status_torcer.estado === 'ATIVO' && '🌀 Torcer '}
            {jogador.status_torcer.estado === 'MORTO' && '☠ MORTO '}
            {jogador.status_torcer.estado === 'CURADO' && '✓ curado '}
            {jogador.status_torcer.estado === 'ATIVO' &&
              `${jogador.status_torcer.rodadas_ate_morte_restantes}`}
          </span>
        )}

        {jogador.pacto_ativo && (
          <span
            style={{
              ...S.badge,
              background: 'rgba(168, 85, 247, 0.25)',
              color: C.roxo,
              borderColor: C.roxo,
            }}
          >
            ✦ Pacto ativo
          </span>
        )}

        {jogador.mugen_ativo && (
          <span
            style={{
              ...S.badge,
              background: 'rgba(34, 211, 238, 0.2)',
              color: C.cyan,
              borderColor: C.cyan,
            }}
          >
            Mugen
          </span>
        )}
      </div>

      {/* Ações */}
      <div style={S.acoes}>
        <button
          type="button"
          onClick={onToggleSwitch}
          disabled={!onToggleSwitch}
          style={{
            ...S.botao,
            ...(jogador.estado_foguinho === 'ON' ? S.botaoOn : {}),
            ...(onToggleSwitch ? {} : S.botaoDisabled),
          }}
        >
          {jogador.estado_foguinho === 'ON' ? '🔥 EA ON' : '○ EA OFF'}
        </button>

        <button
          type="button"
          onClick={onAtivarPacto}
          disabled={!pode_pacto || !onAtivarPacto}
          style={{
            ...S.botaoPacto,
            ...(!pode_pacto || !onAtivarPacto ? S.botaoDisabled : {}),
          }}
          title={
            pode_pacto
              ? 'Ativar Pacto Vinculativo (uso único)'
              : 'Pacto não disponível'
          }
        >
          {pacto_label}
        </button>
      </div>

      {/* Mão */}
      {jogador.cartas_mao.length === 0 ? (
        <div style={S.maoVazia}>Mão vazia</div>
      ) : (
        <div style={S.maoWrap}>
          {jogador.cartas_mao.map((carta, idx) => {
            const total = jogador.cartas_mao.length;
            const offset = idx - (total - 1) / 2;
            const rot = offset * 5;
            const tx = offset * 55;
            const ty = Math.abs(offset) * 8;
            return (
              <button
                key={carta.id}
                type="button"
                onClick={() => onUsarCarta?.(carta.id)}
                disabled={!onUsarCarta}
                style={{
                  ...S.carta,
                  transform: `translateX(calc(-50% + ${tx}px)) translateY(${ty}px) rotate(${rot}deg)`,
                  borderTop: `3px solid ${corTipo(carta.tipo)}`,
                  cursor: onUsarCarta ? 'pointer' : 'default',
                }}
                title={`${carta.nome} (${carta.tipo} · raridade ${carta.raridade})`}
              >
                <span style={{ ...S.cartaTipo, color: corTipo(carta.tipo) }}>
                  {carta.tipo}
                </span>
                <span style={S.cartaNome}>{carta.nome}</span>
                <span style={S.cartaRaridade}>R{carta.raridade}</span>
              </button>
            );
          })}
        </div>
      )}
    </div>
  );
}

export default PainelJogador;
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