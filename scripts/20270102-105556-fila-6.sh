cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/CartaoFeiticeiro.tsx <<'EOF'
import React from 'react';
export interface CartaoFeiticeiroProps { nome: string; pv: number; pvMax: number; almaSegmentos?: number; ea: number; eaMax: number; eaOn: boolean }
export function CartaoFeiticeiro({ nome, pv, pvMax, almaSegmentos, ea, eaMax, eaOn }: CartaoFeiticeiroProps): React.ReactElement {
  const segs = almaSegmentos ?? Math.min(4, Math.max(0, Math.ceil((pv / Math.max(1, pvMax)) * 4)));
  const pctEa = Math.round((ea / Math.max(1, eaMax)) * 100);
  return (
    <div style={{ display: 'flex', gap: 8, alignItems: 'center', fontFamily: 'monospace' }}>
      <div style={{ width: 44, height: 44, borderRadius: '50%', border: '2px solid #00a8ff', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 12 }}>{nome.slice(0, 2).toUpperCase()}</div>
      <div style={{ flex: 1 }}>
        <div style={{ fontSize: 11 }}>{nome}</div>
        <div style={{ display: 'flex', gap: 2 }}>{[0, 1, 2, 3].map((i) => <span key={i} style={{ width: 30, height: 8, background: i < segs ? '#22c55e' : '#333', borderRadius: 2 }} />)}</div>
        <div style={{ height: 6, background: '#333', borderRadius: 2, marginTop: 2 }}><div style={{ height: '100%', width: pctEa + '%', background: eaOn ? '#00bcd4' : '#666', borderRadius: 2 }} /></div>
      </div>
    </div>
  );
}
export default CartaoFeiticeiro;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: CartaoFeiticeiro alma 4 + EA (slot 41)" || echo nada
git pull --rebase --autostash origin main || true
git push