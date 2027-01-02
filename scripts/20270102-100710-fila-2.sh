cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || { echo "FALTA src/components $(pwd)"; exit 1; }
cat > src/components/TopoArena.tsx <<'EOF'
import React from 'react';

/** Slots 30–31 — topo: alvo/foco à esquerda + placar 5x5 no centro */
export interface TopoSlot { nome: string; segmentos: number; vivo: boolean }
export interface TopoArenaProps { nomeAlvo: string; armaAlvo?: string | null; foco: boolean; timeP1: TopoSlot[]; timeP2: TopoSlot[] }

const slotStyle = (s: TopoSlot): React.CSSProperties => ({
  width: 22, height: 22, borderRadius: '50%', border: '1px solid #00a8ff',
  background: s.vivo ? (s.segmentos >= 3 ? '#22c55e' : s.segmentos >= 1 ? '#f59e0b' : '#ef4444') : '#222',
  opacity: s.vivo ? 1 : 0.35, display: 'inline-flex', alignItems: 'center', justifyContent: 'center',
  fontSize: 9, color: '#fff',
});

const cinco = (t: TopoSlot[]): TopoSlot[] => {
  const out: TopoSlot[] = [];
  for (let i = 0; i < 5; i++) out.push(t[i] ?? { nome: '', segmentos: 0, vivo: false });
  return out;
};

export function TopoArena({ nomeAlvo, armaAlvo, foco, timeP1, timeP2 }: TopoArenaProps): React.ReactElement {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, padding: 8, border: '1px solid #333', borderRadius: 6, background: '#1a1a1a' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 180 }}>
        <span style={{ width: 18, height: 18, borderRadius: '50%', border: foco ? '2px solid #ffb300' : '1px dashed #555', boxShadow: foco ? '0 0 8px #ffb300' : 'none' }} />
        <div>
          <div style={{ fontSize: 12, color: foco ? '#ffb300' : '#888' }}>{foco ? nomeAlvo : 'sem alvo'}</div>
          {armaAlvo && <div style={{ fontSize: 10, color: '#888' }}>Arma: {armaAlvo}</div>}
        </div>
      </div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
        {cinco(timeP1).map((s, i) => <span key={'p1-' + i} style={slotStyle(s)} title={s.nome}>{s.nome ? s.nome.slice(0, 1) : ''}</span>)}
        <strong style={{ fontSize: 14, color: '#ffb300' }}>X</strong>
        {cinco(timeP2).map((s, i) => <span key={'p2-' + i} style={slotStyle(s)} title={s.nome}>{s.nome ? s.nome.slice(0, 1) : ''}</span>)}
      </div>
      <div style={{ fontSize: 10, color: '#666' }}>5 x 5</div>
    </div>
  );
}
export default TopoArena;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: TopoArena alvo/foco + 5x5 (slots 30-31)" || echo nada
git pull --rebase --autostash origin main || true
git push