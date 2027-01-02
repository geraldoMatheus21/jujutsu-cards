cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/FilaMovimento.tsx <<'EOF'
import React from 'react';
export interface FilaMovimentoProps { total: number; usados: number }
export function FilaMovimento({ total, usados }: FilaMovimentoProps): React.ReactElement {
  const restantes = Math.max(0, total - usados);
  return (
    <div style={{ display: 'flex', gap: 4, alignItems: 'center', fontFamily: 'monospace' }}>
      <span style={{ fontSize: 10, color: '#888' }}>Movimento</span>
      {Array.from({ length: total }, (_, i) => <span key={i} style={{ width: 14, height: 14, borderRadius: '50%', border: '1px solid #00a8ff', background: i < restantes ? '#00a8ff' : 'transparent' }} />)}
      <span style={{ fontSize: 10 }}>{restantes}/{total}</span>
    </div>
  );
}
export default FilaMovimento;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: FilaMovimento (slot 40)" || echo nada
git pull --rebase --autostash origin main || true
git push