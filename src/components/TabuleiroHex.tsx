import React from 'react';
import { hexToPixel, hexKey, hexDistance, type Hex } from '../engine/hexGrid';

export interface TabuleiroHexProps {
  raio?: number; size?: number; p1?: Hex; p2?: Hex; nomeP1?: string; nomeP2?: string;
  p1Visivel?: boolean; p2Visivel?: boolean;
  zoom?: number;
  shikigamis?: Array<{ id: string; nome: string; invocador: 'p1' | 'p2'; posicao_hex?: { q: number; r: number } }>;
  feiticeiroP1?: Hex;
  feiticeiroP2?: Hex;
  rangosVisao?: Array<{ hex: Hex; raio: number; cor: string }>;
  destaque?: string[]; alcance?: number; onHex?: (h: Hex) => void;
}

function pontos(size: number): string {
  const a: string[] = [];
  for (let i = 0; i < 6; i++) { const ang = (Math.PI / 180) * (60 * i - 30); a.push(`${(Math.cos(ang) * size).toFixed(1)},${(Math.sin(ang) * size).toFixed(1)}`); }
  return a.join(' ');
}

export function TabuleiroHex({ raio = 5, size = 30, p1, p2, nomeP1 = 'P1', nomeP2 = 'P2', p1Visivel = true, p2Visivel = true, zoom = 1, shikigamis = [], feiticeiroP1, feiticeiroP2, rangosVisao = [], destaque = [], alcance = 0, onHex }: TabuleiroHexProps): React.ReactElement {
  const cells: Hex[] = [];
  const dentro = (h: Hex): boolean => hexDistance({ q: 0, r: 0 }, h) <= raio;
  const posicaoP1 = p1 && dentro(p1) && p1Visivel ? feiticeiroP1 ?? p1 : undefined;
  const posicaoP2 = p2 && dentro(p2) && p2Visivel ? feiticeiroP2 ?? p2 : undefined;
  for (let q = -raio; q <= raio; q++) {
    for (let r = -raio; r <= raio; r++) {
      if (hexDistance({ q: 0, r: 0 }, { q, r }) <= raio) cells.push({ q, r });
    }
  }
  const pts = pontos(size - 1);
  const limite = size * Math.sqrt(3) * (raio + 0.5);
  const altura = size * 1.5 * (raio + 0.5);
  const taso = (h: Hex, key: string, nome: string, cor: string) => {
    const { x, y } = hexToPixel(h, size);
    return (<g key={key}>
      <circle cx={x} cy={y} r={16} fill={cor} stroke="#00a8ff" strokeWidth={4} style={{ filter: 'drop-shadow(0 0 7px #00a8ff)' }} />
      <text x={x} y={y + 4} textAnchor="middle" fontSize={11} fill="#fff" fontWeight="bold">{nome.slice(0, 2).toUpperCase()}</text>
      <text x={x} y={y + 32} textAnchor="middle" fontSize={10} fill="#eee">{nome}</text>
    </g>);
  };
  return (<div style={{ width: '100%', minHeight: 420, overflow: 'auto', background: 'linear-gradient(145deg,#050507,#101014 55%,#050507)', border: '1px solid #00a8ff', borderRadius: 10, boxShadow: '0 0 24px rgba(0,168,255,.28), inset 0 0 35px rgba(0,0,0,.95)', display: 'flex', alignItems: 'stretch', justifyContent: 'center' }}>
    <svg viewBox={`${-limite} ${-altura} ${limite * 2} ${altura * 2}`} preserveAspectRatio="xMidYMid meet" style={{ width: `${100 * zoom}%`, height: `${100 * zoom}%`, minHeight: 420 * zoom, minWidth: 420 * zoom, display: 'block', flexShrink: 0 }}>
      {rangosVisao.map((r,i)=>{const {x,y}=hexToPixel(r.hex,size);return <circle key={`visao-${i}`} cx={x} cy={y} r={size*Math.sqrt(3)*(r.raio+0.5)} fill={r.cor} fillOpacity={0.08} stroke={r.cor} strokeOpacity={0.45} strokeWidth={2} strokeDasharray="5 5" pointerEvents="none"/>})}
      {cells.map((h) => { const { x, y } = hexToPixel(h, size); const key = hexKey(h);
        return <polygon key={key} points={pts} transform={`translate(${x},${y})`} fill={destaque.includes(key) ? '#00a8ff' : (p1 && hexDistance(h, p1) <= alcance) || (p2 && hexDistance(h, p2) <= alcance) ? '#111820' : '#070709'} stroke="#00a8ff" strokeOpacity={0.32} strokeWidth={1.2} onClick={() => onHex?.(h)} style={{ cursor: onHex ? 'pointer' : 'default', filter: 'drop-shadow(0 0 3px rgba(0,168,255,.18))' }} />; })}
      {posicaoP1 && taso(posicaoP1, 'taso-p1', nomeP1, '#1e88e5')}
      {posicaoP2 && taso(posicaoP2, 'taso-p2', nomeP2, '#e65100')}
      {shikigamis.filter(s=>s.posicao_hex&&dentro(s.posicao_hex)).map(s=>{
        const h=s.posicao_hex as Hex;
        const {x,y}=hexToPixel(h,size);
        const cor=s.invocador==='p1'?'#1e88e5':'#e65100';
        return <g key={s.id}>
          <circle cx={x} cy={y} r={18} fill="#050507" stroke="#00a8ff" strokeWidth={4} style={{ filter: 'drop-shadow(0 0 8px #00a8ff)' }}/>
          <text x={x} y={y+4} textAnchor="middle" fontSize={10} fill="#fff" fontWeight="bold">+1</text>
          <text x={x} y={y+34} textAnchor="middle" fontSize={9} fill="#fff">{s.nome}</text>
        </g>;
      })}
    </svg>
  </div>);
}
export default TabuleiroHex;
