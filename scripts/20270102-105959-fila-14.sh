cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/cliqueHex.ts <<'EOF'
import { hexDistance, type Hex } from './hexGrid';

/** Slot 37 — guard do clique no hex */
export function podeClicarHex(vezCpu: boolean, encerrada: boolean): boolean { return !vezCpu && !encerrada; }

export function hexValidoParaMover(de: Hex, para: Hex, raio: number): boolean {
  return hexDistance(de, para) === 1 && hexDistance({ q: 0, r: 0 }, para) <= raio;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: cliqueHex guard (slot 37)" || echo nada
git pull --rebase --autostash origin main || true
git push