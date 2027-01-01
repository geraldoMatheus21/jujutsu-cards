#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
[ -d "$R/src" ] || { echo "ERRO: raiz do repo nao encontrada ($R)" >&2; exit 1; }
python3 - "$R/src/components/TabuleiroHex.tsx" <<'PY'
import sys
p=sys.argv[1]
s=r'''import React from 'react';
import { hexToPixel, hexRing, hexKey, type Hex } from '../engine/hexGrid';

export interface TabuleiroHexProps {
  raio?: number; size?: number; p1?: Hex; p2?: Hex; nomeP1?: string; nomeP2?: string;
  destaque?: string[]; onHex?: (h: Hex) => void;
}

function pontos(size: number): string {
  const a: string[] = [];
  for (let i = 0; i < 6; i++) { const ang = (Math.PI / 180) * (60 * i - 30); a.push(`${(Math.cos(ang) * size).toFixed(1)},${(Math.sin(ang) * size).toFixed(1)}`); }
  return a.join(' ');
}

export function TabuleiroHex({ raio = 5, size = 30, p1, p2, nomeP1 = 'P1', nomeP2 = 'P2', destaque = [], onHex }: TabuleiroHexProps): React.ReactElement {
  const cells = hexRing({ q: 0, r: 0 }, raio);
  const pts = pontos(size - 1);
  const taso = (h: Hex, key: string, nome: string, cor: string) => {
    const { x, y } = hexToPixel(h, size);
    return (<g key={key}>
      <circle cx={x} cy={y} r={16} fill={cor} stroke="#0b0d12" strokeWidth={2} />
      <text x={x} y={y + 4} textAnchor="middle" fontSize={11} fill="#fff" fontWeight="bold">{nome.slice(0, 2).toUpperCase()}</text>
      <text x={x} y={y + 32} textAnchor="middle" fontSize={10} fill="#eee">{nome}</text>
    </g>);
  };
  return (<div style={{ overflow: 'auto', background: '#0d0d0d', borderRadius: 8 }}>
    <svg viewBox="-420 -320 840 660" style={{ width: '100%', display: 'block' }}>
      {cells.map((h) => { const { x, y } = hexToPixel(h, size); const key = hexKey(h);
        return <polygon key={key} points={pts} transform={`translate(${x},${y})`} fill={destaque.includes(key) ? '#2e7d32' : '#1b1b1b'} stroke="#3a3a3a" onClick={() => onHex?.(h)} style={{ cursor: onHex ? 'pointer' : 'default' }} />; })}
      {p1 && taso(p1, 'taso-p1', nomeP1, '#1e88e5')}
      {p2 && taso(p2, 'taso-p2', nomeP2, '#e65100')}
    </svg>
  </div>);
}
export default TabuleiroHex;
'''
open(p,'w',encoding='utf-8').write(s); print('OK:',p)
PY