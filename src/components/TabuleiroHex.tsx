import React from 'react';
import { hexToPixel, hexRing, hexKey, type Hex } from '../engine/hexGrid';
export interface TabuleiroHexProps { raio?: number; size?: number; p1?: Hex; p2?: Hex; destaque?: string[]; onHex?: (h: Hex) => void; }
export function TabuleiroHex({ raio = 5, size = 28, p1, p2, destaque = [], onHex }: TabuleiroHexProps): React.ReactElement {
  const cells = hexRing({ q: 0, r: 0 }, raio);
  return (<svg viewBox="-400 -300 800 600" style={{ width: '100%', background: '#111' }}>
    {cells.map((h) => { const { x, y } = hexToPixel(h, size); const key = hexKey(h);
      const fill = p1 && hexKey(p1) === key ? '#1e88e5' : p2 && hexKey(p2) === key ? '#e65100' : destaque.includes(key) ? '#2e7d32' : '#222';
      return <polygon key={key} points="-24,14 -14,24 14,24 24,14 14,-24 -14,-24" transform={`translate(${x},${y})`} fill={fill} stroke="#444" onClick={() => onHex?.(h)} />; })}
  </svg>);
}
export default TabuleiroHex;
