cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || exit 1
cat > tests/replay-resumo.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { resumoSnapshot } from '../src/engine/replayResumo';
describe('resumo snapshot', () => {
  it('formata', () => { expect(resumoSnapshot({ turno: 4, posicoes: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } }, alma: { p1: 3, p2: 2 }, switchEa: { p1: 'OFF', p2: 'ON' }, pontos_movimento: 5 })).toBe('T4 · alma 3/2 · mov 5'); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: replay resumo" || echo nada
git pull --rebase --autostash origin main || true
git push