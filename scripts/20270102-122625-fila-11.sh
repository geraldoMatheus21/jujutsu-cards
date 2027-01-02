cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || exit 1
cat > tests/helpers-wireframe.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { podeDominar } from '../src/engine/dominioHelper';
import { alvoEmFoco } from '../src/engine/focoAlvo';
import { slotsTopo } from '../src/engine/sumarioTopo';
import { probKokusenDe, rolarKokusen } from '../src/engine/kokusen';
describe('helpers wireframe', () => {
  it('kokusen', () => { expect(probKokusenDe(10)).toBe(0.5); expect(rolarKokusen(0.5, () => 0.1)).toBe(true); });
  it('foco', () => { expect(alvoEmFoco({ oponente: 'p2', jogadores: { p1: {}, p2: { pv_atual: 10, ficha: { name: 'X' } } } } as any).nome).toBe('X'); });
  it('slotsTopo', () => { const s = slotsTopo({ jogadores: { p1: { pv_atual: 100, pv_max: 100, ficha: { name: 'A' } }, p2: { pv_atual: 0, pv_max: 100, ficha: { name: 'B' } } } } as any); expect(s.timeP1[0].segmentos).toBe(4); expect(s.timeP2[0].vivo).toBe(false); });
  it('dominio', () => { expect(podeDominar({ pv_atual: 100, pv_max: 100, ea_atual: 100, ea_max: 100 } as any).ok).toBe(false); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: helpers wireframe" || echo nada
git pull --rebase --autostash origin main || true
git push