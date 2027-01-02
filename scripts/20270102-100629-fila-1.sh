cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || { echo "FALTA src/components $(pwd)"; exit 1; }
cat > src/components/ArenaLayout.tsx <<'EOF'
import React from 'react';

/** Slot 29 — layout wireframe: topo / centro (grid + coluna direita) / dock */
export interface ArenaLayoutProps { topo: React.ReactNode; centro: React.ReactNode; coluna: React.ReactNode; dock: React.ReactNode }

export function ArenaLayout({ topo, centro, coluna, dock }: ArenaLayoutProps): React.ReactElement {
  return (
    <div style={{ display: 'grid', gridTemplateRows: 'auto minmax(0,1fr) auto', gap: 10, padding: 10, background: '#0d0d0d', color: '#eee', fontFamily: 'monospace', minHeight: '100vh' }}>
      {topo}
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr) 320px', gap: 10 }}>
        <div style={{ minWidth: 0 }}>{centro}</div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>{coluna}</div>
      </div>
      {dock}
    </div>
  );
}
export default ArenaLayout;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: ArenaLayout 3 zonas (slot 29)" || echo nada
git pull --rebase --autostash origin main || true
git push