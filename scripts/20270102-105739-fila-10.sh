cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/PainelAtributos.tsx <<'EOF'
import React from 'react';
export const ROTULOS_10: Record<string, string> = {
  controle_ea: 'Controle de EA', forca_bruta: 'Forca Bruta', tecnica_de_luta: 'Tecnica de Luta',
  habilidade_armas: 'Habilidade com Armas', alma: 'Alma', energia_amaldicoada: 'Energia Amaldicoada',
  nucleo_switch: 'Nucleo/Switch', tecnicas_barreira: 'Tecnicas com Barreira', precisao_ea: 'Precisao de EA',
  probabilidade_kokusen: 'Probabilidade do Kokusen',
};
export interface PainelAtributosProps { atributos: Record<string, number>; nucleo?: string }
export function PainelAtributos({ atributos, nucleo }: PainelAtributosProps): React.ReactElement {
  return (
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0,1fr))', gap: 4, fontFamily: 'monospace', fontSize: 10 }}>
      {Object.keys(ROTULOS_10).map((k) => (
        <div key={k} style={{ display: 'flex', justifyContent: 'space-between', borderBottom: '1px solid #222', padding: '2px 0' }}>
          <span style={{ color: '#999' }}>{ROTULOS_10[k]}</span><strong>{atributos[k] ?? '—'}</strong>
        </div>
      ))}
      {nucleo && <div style={{ gridColumn: '1 / -1', fontSize: 10, color: '#f59e0b' }}>Nucleo: {nucleo}</div>}
    </div>
  );
}
export default PainelAtributos;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: PainelAtributos 1-10 (slot 45)" || echo nada
git pull --rebase --autostash origin main || true
git push