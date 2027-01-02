cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/DockSkills.tsx <<'EOF'
import React from 'react';
export interface SkillItem { id: string; nome: string; custoEa: number; alcance?: string; dado?: string; disabled?: boolean }
export interface DockSkillsProps { skills: SkillItem[]; onUsar: (id: string) => void }
export function DockSkills({ skills, onUsar }: DockSkillsProps): React.ReactElement {
  return (
    <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', fontFamily: 'monospace' }}>
      {skills.map((s) => (
        <button key={s.id} type="button" disabled={s.disabled} onClick={() => onUsar(s.id)} style={{ fontSize: 10, padding: '4px 8px', borderRadius: 4, border: '1px solid #444', background: '#181818', color: '#eee', cursor: s.disabled ? 'not-allowed' : 'pointer', opacity: s.disabled ? 0.45 : 1 }}>
          <strong>{s.nome}</strong> · {s.custoEa} EA{s.alcance ? ' · ' + s.alcance : ''}{s.dado ? ' · ' + s.dado : ''}
        </button>
      ))}
    </div>
  );
}
export default DockSkills;
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: DockSkills (slot 43)" || echo nada
git pull --rebase --autostash origin main || true
git push