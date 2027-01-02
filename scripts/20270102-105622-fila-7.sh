cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/InventarioArmas.tsx <<'EOF'
import React from 'react';
export interface InventarioArmasProps { armas: string[]; equipada: string | null; onEquipar: (nome: string) => void }
export function InventarioArmas({ armas, equipada, onEquipar }: InventarioArmasProps): React.ReactElement {
  return (
    <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', fontFamily: 'monospace' }}>
      {armas.length === 0 && <span style={{ fontSize: 10, color: '#666' }}>sem armas</span>}
      {armas.map((a) => (
        <button key={a} type="button" onClick={() => onEquipar(a)} style={{ fontSize: 10, padding: '2px 6px', borderRadius: 4, border: '1px solid ' + (equipada === a ? '#ffb300' : '#444'), background: equipada === a ? '#3a2d00' : 'transparent', color: '#eee', cursor: 'pointer' }}>{a}{equipada === a ? ' ✓' : ''}</button>
      ))}
    </div>
  );
}
export default InventarioArmas;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: InventarioArmas (slot 42)" || echo nada
git pull --rebase --autostash origin main || true
git push