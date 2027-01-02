cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || exit 1
cat > tests/visao-presenca.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { hexesVisiveis } from '../src/engine/visaoPov';
import { msgPresenca, mudouPresenca } from '../src/engine/presenca';
describe('visao/presenca', () => {
  it('visiveis', () => { expect(hexesVisiveis({ posicao_hex: { p1: { q: 0, r: 0 }, p2: { q: 1, r: 0 } } } as any, 'p1', 1).length).toBe(7); });
  it('presenca', () => { expect(mudouPresenca(false, true)).toBe(true); expect(msgPresenca('A', 'B')).toContain('A'); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: visao/presenca" || echo nada
git pull --rebase --autostash origin main || true
git push