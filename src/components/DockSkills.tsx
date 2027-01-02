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
