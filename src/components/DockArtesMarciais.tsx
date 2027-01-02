import React, { useState } from 'react';
export interface ArteItem { id: string; nome: string; danoMedio: number; disabled?: boolean }
export interface DockArtesMarciaisProps { artes: ArteItem[]; onUsar: (id: string) => void }
export function DockArtesMarciais({ artes, onUsar }: DockArtesMarciaisProps): React.ReactElement {
  const [i, setI] = useState(0);
  if (artes.length === 0) return (<div style={{ fontFamily: 'monospace', fontSize: 10, color: '#666' }}>sem artes marciais</div>);
  const a = artes[i % artes.length];
  return (
    <div style={{ border: '1px solid #333', borderRadius: 6, background: '#111', padding: 6, fontFamily: 'monospace' }}>
      <div style={{ fontSize: 10, color: '#888' }}>Artes Marciais</div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
        <button type="button" onClick={() => setI((i - 1 + artes.length) % artes.length)}>◀</button>
        <button type="button" disabled={a.disabled} onClick={() => onUsar(a.id)}>{a.nome} · medio {a.danoMedio.toFixed(1)}</button>
        <button type="button" onClick={() => setI((i + 1) % artes.length)}>▶</button>
        <span style={{ fontSize: 9, color: '#666' }}>{i + 1}/{artes.length}</span>
      </div>
    </div>
  );
}
export default DockArtesMarciais;
