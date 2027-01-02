import React from 'react';
export interface TasoTokenProps { nome: string; cor: string; barreira?: number; selecionado?: boolean }
export function TasoToken({ nome, cor, barreira = 0, selecionado = false }: TasoTokenProps): React.ReactElement {
  return (
    <g>
      <circle cx={0} cy={0} r={16} fill={cor} stroke={selecionado ? '#ffb300' : '#00a8ff'} strokeWidth={4} />
      <text x={0} y={4} textAnchor="middle" fontSize={11} fill="#fff" fontWeight="bold">{nome.slice(0, 2).toUpperCase()}</text>
      <text x={0} y={32} textAnchor="middle" fontSize={10} fill="#eee">{nome}</text>
      {barreira > 0 && <circle cx={0} cy={0} r={20} fill="none" stroke={['#9ca3af', '#6b7280', '#4b5563', '#374151'][Math.min(3, barreira - 1)]} strokeWidth={2} />}
    </g>
  );
}
export default TasoToken;
