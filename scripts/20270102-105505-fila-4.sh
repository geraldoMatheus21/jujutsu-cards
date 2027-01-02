cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/DockCondicoes.tsx <<'EOF'
import React, { useState } from 'react';
export interface CondicaoItem { id: string; nome: string; turnos: number; quebra?: string; podeUsar?: boolean }
export interface DockCondicoesProps { itens: CondicaoItem[]; onAtivar: (id: string) => void }
export function DockCondicoes({ itens, onAtivar }: DockCondicoesProps): React.ReactElement {
  const [i, setI] = useState(0);
  if (itens.length === 0) return (<div style={{ fontFamily: 'monospace', fontSize: 10, color: '#666' }}>sem condicoes</div>);
  const c = itens[i % itens.length];
  return (
    <div style={{ border: '1px solid #333', borderRadius: 6, background: '#111', padding: 6, fontFamily: 'monospace' }}>
      <div style={{ fontSize: 10, color: '#888' }}>Condicoes</div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
        <button type="button" onClick={() => setI((i - 1 + itens.length) % itens.length)}>◀</button>
        <button type="button" disabled={c.podeUsar === false} onClick={() => onAtivar(c.id)}>{c.nome} · {c.turnos}t{c.quebra ? ' · quebra: ' + c.quebra : ''}</button>
        <button type="button" onClick={() => setI((i + 1) % itens.length)}>▶</button>
        <span style={{ fontSize: 9, color: '#666' }}>{i + 1}/{itens.length}</span>
      </div>
    </div>
  );
}
export default DockCondicoes;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockCondicoes paginado (slot 39)" || echo nada
git pull --rebase --autostash origin main || true
git push