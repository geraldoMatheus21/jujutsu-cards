cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || { echo "FALTA src/components $(pwd)"; exit 1; }
cat > src/components/ColunaDireita.tsx <<'EOF'
import React, { useState } from 'react';
import type { LogEntry } from '../types/game';

/** Slots 32–33 — coluna direita: log com filtros + fila T1 x T2 */
type Filtro = 'TODOS' | 'P1' | 'P2' | 'HEX' | 'SISTEMA';
const ehSistema = (l: LogEntry): boolean => l.tipo === 'inicio_turno' || l.tipo === 'fim_turno' || l.tipo === 'vitoria' || l.tipo === 'status';

export interface ColunaDireitaProps { logs: LogEntry[]; t1?: string; t2?: string }

export function ColunaDireita({ logs, t1 = 'T1', t2 = 'T2' }: ColunaDireitaProps): React.ReactElement {
  const [filtro, setFiltro] = useState<Filtro>('TODOS');
  const vis = logs.filter((l) => {
    if (filtro === 'TODOS') return true;
    if (filtro === 'P1') return l.autor === 'p1' || l.alvo === 'p1';
    if (filtro === 'P2') return l.autor === 'p2' || l.alvo === 'p2';
    if (filtro === 'HEX') return /\(-?\d+,\s*-?\d+\)|hex/i.test(l.mensagem);
    return ehSistema(l);
  }).slice(-60);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ border: '1px solid #333', borderRadius: 6, background: '#111', padding: 6 }}>
        <div style={{ display: 'flex', gap: 4, marginBottom: 4 }}>
          {(['TODOS', 'P1', 'P2', 'HEX', 'SISTEMA'] as Filtro[]).map((f) => (
            <button key={f} type="button" onClick={() => setFiltro(f)} style={{ fontSize: 10, padding: '2px 6px', borderRadius: 4, cursor: 'pointer', border: '1px solid ' + (filtro === f ? '#00a8ff' : '#444'), background: filtro === f ? '#003b57' : 'transparent', color: '#eee' }}>{f}</button>
          ))}
        </div>
        <div style={{ maxHeight: 260, overflowY: 'auto', fontSize: 10 }}>
          {vis.map((l, i) => <div key={i} style={{ marginBottom: 2 }}><span style={{ color: '#666' }}>T{l.turno} [{l.fase}]</span> <span style={{ color: '#888' }}>{l.tipo}</span> {l.mensagem}</div>)}
        </div>
      </div>
      <div style={{ border: '1px solid #333', borderRadius: 6, background: '#111', padding: 6 }}>
        <div style={{ fontSize: 11, color: '#888', marginBottom: 4 }}>Fila de jogadas</div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <span style={{ width: 26, height: 26, borderRadius: '50%', border: '2px solid #1e88e5', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 10 }}>{t1}</span>
          <strong style={{ color: '#ffb300' }}>x</strong>
          <span style={{ width: 26, height: 26, borderRadius: '50%', border: '2px solid #e65100', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 10 }}>{t2}</span>
          <span style={{ fontSize: 10, color: '#666' }}>{logs.length} eventos</span>
        </div>
      </div>
    </div>
  );
}
export default ColunaDireita;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: ColunaDireita log+filtros + fila T1xT2 (slots 32-33)" || echo nada
git pull --rebase --autostash origin main || true
git push