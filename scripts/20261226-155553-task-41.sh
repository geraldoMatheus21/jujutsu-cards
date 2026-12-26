#!/usr/bin/env bash
# task-41-write.sh — atualiza src/components/CardPersonagem.tsx
set -euo pipefail

echo "==> task-41-write: CardPersonagem (Vocação + Inventário)"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/CardPersonagem.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Página 1 — Card do personagem (Jujutsu Cards) — task 41.
 *
 * Expande o CardPersonagem (task 12) com:
 *   - Modal de Vocação (descreve cada vocação via rules-global.ajustes_vocacao)
 *   - Modal de Inventário de Armas (slot equipado + stats do item via rules-global.itens)
 *
 * Botões Vocação/Inventário agora abrem os modais. Botão MEA continua
 * com o foguinho do switch. Fecha modal por clique no backdrop ou X.
 */

import { useMemo, useState } from 'react';
import type { CSSProperties, ReactNode } from 'react';
import rulesGlobal from '../../data/config/rules-global.json';
import {
  aplicarSwitch,
  type SwitchEstado,
  type Personagem as PersonagemMotor,
} from '../engine/switchEa';
import type { Grau } from '../engine/mitigacao';

export interface SkillRender {
  id: string;
  nome: string;
  descricao: string;
}

export interface PersonagemCard {
  id: string;
  name: string;
  arc?: string;
  schema_slots: {
    '1_grau': Grau;
    '2_categoria_taxonomica': string[];
    '3_pv_base': number;
    '4_ea_base': number;
    '5_def_base': number;
    '6_atk_base': number;
    '7_manipulacao_ea': string;
    '8_vocacao': string[];
    '9_inventario': {
      weapon_slots: number;
      equipped_weapon: string | null;
      deck_capacity: string;
      pending_tasks: string[];
    };
    '10_removido': null;
    '11_estado_ea_switch': {
      ui_control: string;
      default_state: SwitchEstado;
      targets: string[];
    };
  };
  nivel_barreira: 0 | 1 | 2 | 3 | 4;
  skills: SkillRender[];
}

export interface CardPersonagemProps {
  personagem: PersonagemCard;
  onToggleSwitch?: (novoEstado: SwitchEstado) => void;
}

interface CorBarreira {
  nome: string;
  cor: string | null;
  descricao: string;
}

type ModalAberta = 'vocacao' | 'inventario' | null;

function lerCorBarreira(nivel: number): CorBarreira {
  const cores = (rulesGlobal as any).cores?.nivel_barreira;
  const entry = cores?.[String(nivel)];
  return entry ?? { nome: 'Nenhuma', cor: null, descricao: 'Inativo' };
}

interface VocacaoInfo {
  efeito?: string;
  alvos?: string[];
  nota?: string;
}

function infoVocacao(nome: string): VocacaoInfo | null {
  const a = (rulesGlobal as any).ajustes_vocacao;
  const entry = a?.[nome];
  if (!entry) return null;
  return entry as VocacaoInfo;
}

interface ArmaInfo {
  nome?: string;
  descricao?: string;
  raridade?: number;
  raridade_grau?: string;
  efeito?: Record<string, unknown>;
}

function infoItem(weapon_id: string | null): ArmaInfo | null {
  if (!weapon_id) return null;
  const itens = (rulesGlobal as any).itens;
  const entry = itens?.[weapon_id];
  if (!entry) return null;
  return entry as ArmaInfo;
}

export function CardPersonagem({ personagem, onToggleSwitch }: CardPersonagemProps) {
  const [estadoSwitch, setEstadoSwitch] = useState<SwitchEstado>(
    personagem.schema_slots['11_estado_ea_switch'].default_state
  );
  const [modalAberta, setModalAberta] = useState<ModalAberta>(null);

  const switchResult = useMemo(
    () => aplicarSwitch(personagem as unknown as PersonagemMotor, estadoSwitch),
    [personagem, estadoSwitch]
  );

  const barreira = lerCorBarreira(personagem.nivel_barreira);
  const corBarreira = barreira.cor ?? '#444';

  function toggle() {
    const novo: SwitchEstado = estadoSwitch === 'ON' ? 'OFF' : 'ON';
    setEstadoSwitch(novo);
    onToggleSwitch?.(novo);
  }

  const stats = switchResult.stats_efetivos;
  const statsBase = switchResult.stats_base;
  const vocacao = personagem.schema_slots['8_vocacao'];
  const inventario = personagem.schema_slots['9_inventario'];
  const armaEquipada = inventario.equipped_weapon;
  const armaInfo = infoItem(armaEquipada);

  return (
    <div style={{ display: 'flex', gap: '1rem', fontFamily: 'sans-serif', maxWidth: 900 }}>
      {/* Coluna esquerda */}
      <div
        style={{
          flex: '0 0 280px',
          border: `3px solid ${corBarreira}`,
          borderRadius: 12,
          padding: '1rem',
        }}
      >
        <div style={{ fontSize: '0.8rem', opacity: 0.7 }}>
          {personagem.schema_slots['1_grau']}
        </div>
        <div style={{ fontSize: '1.2rem', fontWeight: 700 }}>{personagem.name}</div>

        <div
          style={{
            height: 240,
            background: 'linear-gradient(135deg, #2b2b3a, #444)',
            borderRadius: 8,
            margin: '0.75rem 0',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            position: 'relative',
            color: 'rgba(255,255,255,0.4)',
            fontSize: '0.9rem',
          }}
        >
          [arte / retrato]
          <button
            type="button"
            title="Alternar estado"
            aria-label="Alternar estado"
            onClick={toggle}
            style={{
              position: 'absolute',
              right: 8,
              top: 8,
              background: 'rgba(0,0,0,0.5)',
              color: '#fff',
              border: 'none',
              borderRadius: 999,
              width: 32,
              height: 32,
              cursor: 'pointer',
            }}
          >
            &gt;
          </button>
        </div>

        <div
          style={{
            background: 'rgba(0,0,0,0.06)',
            borderRadius: 999,
            padding: '0.4rem 0.9rem',
            textAlign: 'center',
            fontWeight: 600,
          }}
        >
          {personagem.skills.length} golpes
        </div>
      </div>

      {/* Coluna direita */}
      <div
        style={{
          flex: 1,
          border: '1px solid #ccc',
          borderRadius: 12,
          padding: '1rem',
          display: 'flex',
          flexDirection: 'column',
          maxHeight: 540,
        }}
      >
        {/* Status base */}
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(3, 1fr)',
            gap: '0.5rem',
            marginBottom: '0.75rem',
          }}
        >
          <StatBox label="PV" valor={stats.pv_base} base={statsBase.pv_base} />
          <StatBox label="DEF" valor={stats.def_base} base={statsBase.def_base} />
          <StatBox label="ATK" valor={stats.atk_base} base={statsBase.atk_base} />
        </div>

        {/* Atalhos */}
        <div
          style={{
            display: 'flex',
            gap: '0.5rem',
            marginBottom: '0.75rem',
            flexWrap: 'wrap',
          }}
        >
          <BotaoAtalho
            label={estadoSwitch === 'ON' ? 'MEA 🔥 ON' : 'MEA ○ OFF'}
            ativo={estadoSwitch === 'ON'}
            onClick={toggle}
          />
          <BotaoAtalho label="Vocação" onClick={() => setModalAberta('vocacao')} />
          <BotaoAtalho label="Inventário" onClick={() => setModalAberta('inventario')} />
        </div>

        {/* Rolagem */}
        <div style={{ flex: 1, overflowY: 'auto', paddingRight: 4 }}>
          <div
            style={{
              display: 'flex',
              gap: '0.35rem',
              flexWrap: 'wrap',
              marginBottom: '0.75rem',
            }}
          >
            {personagem.schema_slots['2_categoria_taxonomica'].map((tag) => (
              <span
                key={tag}
                style={{
                  background: 'rgba(0,0,0,0.06)',
                  padding: '0.15rem 0.5rem',
                  borderRadius: 999,
                  fontSize: '0.75rem',
                }}
              >
                {tag}
              </span>
            ))}
            <span
              style={{
                background: corBarreira,
                color: '#fff',
                padding: '0.15rem 0.5rem',
                borderRadius: 999,
                fontSize: '0.75rem',
                fontWeight: 600,
              }}
              title={barreira.descricao}
            >
              Barreira {personagem.nivel_barreira}
            </span>
          </div>

          {personagem.skills.length === 0 ? (
            <p style={{ opacity: 0.6, fontStyle: 'italic', fontSize: '0.85rem' }}>
              Sem skills neste recorte.
            </p>
          ) : (
            <ul
              style={{
                listStyle: 'none',
                padding: 0,
                margin: 0,
                display: 'flex',
                flexDirection: 'column',
                gap: '0.5rem',
              }}
            >
              {personagem.skills.map((skill) => (
                <li
                  key={skill.id}
                  style={{
                    background: 'rgba(0,0,0,0.04)',
                    borderRadius: 8,
                    padding: '0.5rem 0.75rem',
                  }}
                >
                  <div style={{ fontWeight: 600, fontSize: '0.9rem' }}>{skill.nome}</div>
                  <div style={{ fontSize: '0.8rem', opacity: 0.8 }}>{skill.descricao}</div>
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>

      {/* Modal de Vocação */}
      {modalAberta === 'vocacao' && (
        <Modal titulo="Vocação" onClose={() => setModalAberta(null)}>
          {vocacao.length === 0 ? (
            <p style={{ opacity: 0.7 }}>Sem vocação definida.</p>
          ) : (
            vocacao.map((v) => {
              const info = infoVocacao(v);
              return (
                <div
                  key={v}
                  style={{
                    marginBottom: '0.75rem',
                    paddingBottom: '0.75rem',
                    borderBottom: '1px solid #2a2a3a',
                  }}
                >
                  <div style={{ fontWeight: 700, marginBottom: '0.25rem' }}>{v}</div>
                  {info ? (
                    <>
                      {info.efeito && (
                        <div style={{ fontSize: '0.85rem' }}>
                          Efeito: <strong>{info.efeito}</strong>
                        </div>
                      )}
                      {info.alvos && info.alvos.length > 0 && (
                        <div style={{ fontSize: '0.85rem' }}>
                          Alvos: {info.alvos.join(', ')}
                        </div>
                      )}
                      {info.nota && (
                        <div style={{ fontSize: '0.85rem', fontStyle: 'italic', opacity: 0.8 }}>
                          {info.nota}
                        </div>
                      )}
                    </>
                  ) : (
                    <div style={{ fontSize: '0.85rem', opacity: 0.6 }}>
                      Sem descrição no rules-global.
                    </div>
                  )}
                </div>
              );
            })
          )}
        </Modal>
      )}

      {/* Modal de Inventário */}
      {modalAberta === 'inventario' && (
        <Modal titulo="Inventário de Armas" onClose={() => setModalAberta(null)}>
          {armaEquipada ? (
            <div>
              <div style={{ fontWeight: 700, fontSize: '1.05rem', marginBottom: '0.25rem' }}>
                {armaInfo?.nome ?? armaEquipada}
              </div>
              {armaInfo?.descricao && (
                <p style={{ opacity: 0.8, fontSize: '0.9rem', marginTop: 0 }}>
                  {armaInfo.descricao}
                </p>
              )}
              {armaInfo?.raridade && (
                <div style={{ fontSize: '0.85rem', marginBottom: '0.5rem' }}>
                  Raridade: <strong>{armaInfo.raridade}</strong>
                  {armaInfo.raridade_grau ? ` (${armaInfo.raridade_grau})` : ''}
                </div>
              )}
              {armaInfo?.efeito && (
                <div
                  style={{
                    background: 'rgba(0,0,0,0.06)',
                    borderRadius: 8,
                    padding: '0.5rem 0.75rem',
                    fontSize: '0.85rem',
                  }}
                >
                  <div style={{ fontWeight: 600, marginBottom: '0.35rem' }}>Efeitos</div>
                  {(() => {
                    const ef = armaInfo.efeito as Record<string, unknown>;
                    const linhas: ReactNode[] = [];
                    if (typeof ef.dano_ea_mult === 'number') {
                      linhas.push(<div key="dm">Dano EA (multiplicador): ×{ef.dano_ea_mult}</div>);
                    }
                    if (typeof ef.dano_ea_flat === 'number') {
                      linhas.push(<div key="df">Dano EA (plano): +{ef.dano_ea_flat}</div>);
                    }
                    if (typeof ef.range_bonus === 'number') {
                      linhas.push(<div key="rb">Alcance: +{ef.range_bonus} casas</div>);
                    }
                    if (ef.energia_sempre_ativa === true) {
                      linhas.push(<div key="es">EA sempre ativa (não desligável)</div>);
                    }
                    return linhas.length > 0 ? linhas : (
                      <div style={{ opacity: 0.6 }}>Sem efeitos numéricos.</div>
                    );
                  })()}
                </div>
              )}
              <div style={{ marginTop: '0.75rem', fontSize: '0.8rem', opacity: 0.6 }}>
                Slot de arma: {inventario.weapon_slots} · Capacidade: {inventario.deck_capacity}
              </div>
              {inventario.pending_tasks.length > 0 && (
                <div style={{ marginTop: '0.5rem', fontSize: '0.8rem', color: '#f59e0b' }}>
                  Pendências: {inventario.pending_tasks.join(', ')}
                </div>
              )}
            </div>
          ) : (
            <p style={{ opacity: 0.7 }}>Nenhuma arma equipada.</p>
          )}
        </Modal>
      )}
    </div>
  );
}

function StatBox({ label, valor, base }: { label: string; valor: number; base: number }) {
  const mudou = valor !== base;
  return (
    <div
      style={{
        border: '1px solid #ddd',
        borderRadius: 8,
        padding: '0.5rem',
        textAlign: 'center',
      }}
    >
      <div style={{ fontSize: '0.7rem', opacity: 0.6 }}>{label}</div>
      <div
        style={{
          fontWeight: 700,
          fontSize: '1.05rem',
          color: mudou ? '#1a7f37' : 'inherit',
        }}
      >
        {Math.round(valor * 100) / 100}
        {mudou && (
          <span style={{ fontSize: '0.7rem', marginLeft: 4, opacity: 0.6 }}>
            (base {base})
          </span>
        )}
      </div>
    </div>
  );
}

function BotaoAtalho({
  label,
  ativo,
  onClick,
}: {
  label: string;
  ativo?: boolean;
  onClick?: () => void;
}) {
  return (
    <button
      type="button"
      onClick={onClick}
      style={{
        background: ativo ? '#111' : 'transparent',
        color: ativo ? '#fff' : '#111',
        border: '1px solid #111',
        borderRadius: 8,
        padding: '0.4rem 0.8rem',
        cursor: onClick ? 'pointer' : 'default',
        fontWeight: 600,
        fontSize: '0.85rem',
      }}
    >
      {label}
    </button>
  );
}

function Modal({
  titulo,
  onClose,
  children,
}: {
  titulo: string;
  onClose: () => void;
  children: ReactNode;
}) {
  const backdrop: CSSProperties = {
    position: 'fixed',
    inset: 0,
    background: 'rgba(0,0,0,0.7)',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    zIndex: 1000,
  };
  const caixa: CSSProperties = {
    background: '#16161f',
    border: '1px solid #2a2a3a',
    borderRadius: 12,
    padding: '1.5rem',
    minWidth: 340,
    maxWidth: 520,
    maxHeight: '80vh',
    overflowY: 'auto',
    color: '#e8e8f0',
    fontFamily: 'system-ui, sans-serif',
  };
  return (
    <div style={backdrop} onClick={onClose}>
      <div style={caixa} onClick={(e) => e.stopPropagation()}>
        <div
          style={{
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            marginBottom: '1rem',
          }}
        >
          <h3 style={{ margin: 0 }}>{titulo}</h3>
          <button
            type="button"
            onClick={onClose}
            style={{
              background: 'transparent',
              border: '1px solid #2a2a3a',
              borderRadius: 6,
              color: '#e8e8f0',
              padding: '0.2rem 0.6rem',
              cursor: 'pointer',
              fontSize: '0.9rem',
            }}
          >
            ✕
          </button>
        </div>
        {children}
      </div>
    </div>
  );
}

export default CardPersonagem;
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