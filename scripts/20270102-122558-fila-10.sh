cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || exit 1
cat > tests/cliqueHex.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { podeClicarHex, hexValidoParaMover } from '../src/engine/cliqueHex';
describe('cliqueHex', () => {
  it('guard cpu', () => { expect(podeClicarHex(true, false)).toBe(false); expect(podeClicarHex(false, false)).toBe(true); });
  it('mover adjacente', () => { expect(hexValidoParaMover({ q: 0, r: 0 }, { q: 1, r: 0 }, 5)).toBe(true); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: cliqueHex" || echo nada
git pull --rebase --autostash origin main || true
git push