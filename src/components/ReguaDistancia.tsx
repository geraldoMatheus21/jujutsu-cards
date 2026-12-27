/**
 * Régua visual de distância — Jujutsu Cards (task 51).
 */

import React from 'react';

export const ARENA_MIN = 0;
export const ARENA_MAX = 12;

export type Alcance = 'corpo-a-corpo' | 'curta' | 'media' | 'longa' | 'casas';

const FAIXAS: Record<Exclude<Alcance, 'casas'>, [number, number]> = {
  'corpo-a-corpo': [0, 1],
  curta: [1, 2],
  media: [3, 5],
  longa: [6, 12],
};

function faixaDoAlcance(alcance: Alcance | undefined, casas_exatas: number | undefined): [number, number] | null {
  if (!alcance) return null;
  if (alcance === 'casas') {
    if (typeof casas_exatas !== 'number') return null;
    return [casas_exatas, casas_exatas];
  }
  return FAIXAS[alcance];
}

export interface ReguaDistanciaProps {
  distancia: number;
  alcance?: Alcance;
  casas_exatas?: number;
  onAvancar?: () => void;
  onRecuar?: () => void;
  disabled?: boolean;
  label_atacante?: string;
  label_alvo?: string;
}

export function ReguaDistancia({
  distancia, alcance, casas_exatas, onAvancar, onRecuar,
  disabled = false, label_atacante = 'Você', label_alvo = 'Oponente',
}: ReguaDistanciaProps): React.ReactElement {
  const dist = Math.max(ARENA_MIN, Math.min(ARENA_MAX, Math.round(distancia)));
  const faixa = faixaDoAlcance(alcance, casas_exatas);
  const em_alcance = faixa !== null && dist >= faixa[0] && dist <= faixa[1];

  const casas: number[] = [];
  for (let i = ARENA_MIN; i <= ARENA_MAX; i++) casas.push(i);

  const button_style: React.CSSProperties = {
    padding: '4px 10px', border: '1px solid #888', borderRadius: 4,
    background: disabled ? '#ccc' : '#f5f5f5',
    cursor: disabled ? 'not-allowed' : 'pointer',
    fontSize: 12, opacity: disabled ? 0.5 : 1,
  };

  return (
    <div className="regua-distancia" style={{
      padding: 8, border: '1px solid #555', borderRadius: 6,
      background: '#1a1a1a', color: '#eee', fontFamily: 'monospace',
    }}>
      <div style={{
        display: 'flex', justifyContent: 'space-between',
        marginBottom: 6, fontSize: 12, alignItems: 'center',
      }}>
        <span>{label_atacante} ↔ {label_alvo}</span>
        <span style={{
          padding: '2px 8px', borderRadius: 4,
          background: em_alcance ? '#1e88e5' : '#555',
          color: '#fff', fontWeight: 'bold',
        }}>
          {dist} casa{dist !== 1 ? 's' : ''}
          {alcance ? ` (${alcance}${em_alcance ? ' ✓' : ''})` : ''}
        </span>
      </div>

      <div style={{
        position: 'relative', height: 28,
        background: '#333', borderRadius: 4, marginBottom: 6,
      }}>
        {faixa && (
          <div style={{
            position: 'absolute', top: 0, bottom: 0,
            left: `${(faixa[0] / ARENA_MAX) * 100}%`,
            width: `${((faixa[1] - faixa[0]) / ARENA_MAX) * 100}%`,
            background: em_alcance ? 'rgba(30,136,229,0.45)' : 'rgba(30,136,229,0.20)',
            borderRadius: 4,
          }} />
        )}
        <div style={{
          position: 'absolute',
          left: `${(dist / ARENA_MAX) * 100}%`,
          top: '50%', transform: 'translate(-50%, -50%)',
          width: 16, height: 16, borderRadius: '50%',
          background: em_alcance ? '#4fc3f7' : '#ffb300',
          border: '2px solid #fff', boxShadow: '0 0 4px rgba(0,0,0,0.7)',
        }} title={`distância atual = ${dist}`} />
      </div>

      <div style={{
        display: 'flex', justifyContent: 'space-between',
        fontSize: 9, color: '#999', marginBottom: 6,
      }}>
        {casas.map((c) => (
          <span key={c} style={{ width: '100%', textAlign: 'center' }}>{c}</span>
        ))}
      </div>

      <div style={{ display: 'flex', gap: 6, justifyContent: 'center' }}>
        <button type="button" onClick={onAvancar}
          disabled={disabled || dist <= ARENA_MIN} style={button_style}>
          ← Avançar
        </button>
        <button type="button" onClick={onRecuar}
          disabled={disabled || dist >= ARENA_MAX} style={button_style}>
          Recuar →
        </button>
      </div>
    </div>
  );
}

export default ReguaDistancia;
