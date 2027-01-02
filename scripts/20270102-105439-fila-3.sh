cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/DockAtaque.tsx <<'EOF'
import React, { useState } from 'react';
export interface AtaqueVariante { id: string; nome: string; danoMedio: number; disabled?: boolean }
export interface DockAtaqueProps { variantes: AtaqueVariante[]; onUsar: (id: string) => void }
export function DockAtaque({ variantes, onUsar }: DockAtaqueProps): React.ReactElement {
  const [i, setI] = useState(0);
  if (variantes.length === 0) return (<div style={{ fontFamily: 'monospace', fontSize: 10, color: '#666' }}>sem ataques</div>);
  const v = variantes[i % variantes.length];
  return (
    <div style={{ border: '1px solid #333', borderRadius: 6, background: '#111', padding: 6, fontFamily: 'monospace' }}>
      <div style={{ fontSize: 10, color: '#888' }}>ATK basico</div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
        <button type="button" onClick={() => setI((i - 1 + variantes.length) % variantes.length)}>◀</button>
        <button type="button" disabled={v.disabled} onClick={() => onUsar(v.id)}>{v.nome} · medio {v.danoMedio.toFixed(1)}</button>
        <button type="button" onClick={() => setI((i + 1) % variantes.length)}>▶</button>
        <span style={{ fontSize: 9, color: '#666' }}>{i + 1}/{variantes.length}</span>
      </div>
    </div>
  );
}
export default DockAtaque;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockAtaque paginado (slot 38)" || echo nada
git pull --rebase --autostash origin main || true
git push