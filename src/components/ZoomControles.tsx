import React from 'react';
export interface ZoomControlesProps { zoom: number; onZoom: (z: number) => void }
export function ZoomControles({ zoom, onZoom }: ZoomControlesProps): React.ReactElement {
  return (
    <div style={{ display: 'flex', gap: 4, alignItems: 'center', background: '#111', border: '1px solid #333', borderRadius: 6, padding: 4, fontFamily: 'monospace' }}>
      <button type="button" onClick={() => onZoom(Math.max(0.75, zoom - 0.25))}>-</button>
      <span style={{ fontSize: 11 }}>{Math.round(zoom * 100)}%</span>
      <button type="button" onClick={() => onZoom(Math.min(2, zoom + 0.25))}>+</button>
      <button type="button" onClick={() => onZoom(1)}>reset</button>
    </div>
  );
}
export default ZoomControles;
