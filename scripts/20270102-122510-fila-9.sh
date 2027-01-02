cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d tests || exit 1
cat > tests/alcanceHex.test.ts <<'EOF'
import { describe, it, expect } from 'vitest';
import { hexesEmAlcance, hexesComLoS } from '../src/engine/alcanceHex';
describe('alcanceHex', () => {
  it('alcance 1 = 7 hexes', () => { expect(hexesEmAlcance({ q: 0, r: 0 }, 1).length).toBe(7); });
  it('LoS sem bloqueio', () => { expect(hexesComLoS({ q: 0, r: 0 }, 1, new Set()).length).toBe(7); });
});
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "tests: alcanceHex" || echo nada
git pull --rebase --autostash origin main || true
git push