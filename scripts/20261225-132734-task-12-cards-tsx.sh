#!/usr/bin/env bash
# task-12-write.sh — cria src/components/CardPersonagem.tsx
set -euo pipefail

echo "==> task-12-write: components/CardPersonagem.tsx"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/src/components/CardPersonagem.tsx"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
/**
 * Página 1 — Card do personagem (Jujutsu Cards).
 *
 * Layout em 2 colunas (spec §2.1):
 *   - ESQUERDA: grau + nome, arte/retrato com seta ">" (alterna estado),
 *               pílula de golpes (skills.length) no rodapé.
 *   - DIREITA:  status base (PV/DEF/ATK) com valores efetivos do switch,
 *               atalhos (MEA + foguinho ON/OFF, Vocação, Inventário),
 *               área de rolagem interna única com tags taxonômicas,
 *               pill de nivel_barreira com cor, e lista de skills.
 *
 * Consome:
 *   - aplicarSwitch (engine/switchEa) para os stats efetivos + estado do Mugen.
 *   - rules-global.json para cor/descrição de nivel_barreira.
 *
 * Não faz render de arte real (só placeholder) — a imagem fica a cargo
 * do container que usar este componente.
 */

import { useMemo, useState } from 'react';
import rulesGlobal from '../../data/config/rules-global.json';
import {
  aplicarSwitch,
  SwitchEstado,
  Personagem as PersonagemMotor,
} from '../engine/switchEa';
import { Grau } from '../engine/mitigacao';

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

function lerCorBarreira(nivel: number): CorBarreira {
  const cores = (rulesGlobal as any).cores?.nivel_barreira;
  const entry = cores?.[String(nivel)];
  return entry ?? { nome: 'Nenhuma', cor: null, descricao: 'Inativo' };
}

export function CardPersonagem({ personagem, onToggleSwitch }: CardPersonagemProps) {
  const [estadoSwitch, setEstadoSwitch] = useState<SwitchEstado>(
    personagem.schema_slots['11_estado_ea_switch'].default_state
  );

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

  return (
    <div style={{ display: 'flex', gap: '1rem', fontFamily: 'sans-serif', maxWidth: 900 }}>
      {/* Coluna esquerda — card / retrato */}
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

      {/* Coluna direita — stats, atalhos, rolagem */}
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
          <BotaoAtalho label="Vocação" />
          <BotaoAtalho label="Inventário" />
        </div>

        {/* Área de rolagem interna única */}
        <div style={{ flex: 1, overflowY: 'auto', paddingRight: 4 }}>
          {/* Tags + nivel_barreira */}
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

          {/* Skills / Grimório */}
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