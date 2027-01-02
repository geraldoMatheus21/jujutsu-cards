cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/visaoPov.ts <<'EOF'
import type { PartidaEstado } from '../types/game';
import { hexDistance, hexKey, type Hex } from './hexGrid';
export function hexesVisiveis(p: PartidaEstado, id: 'p1' | 'p2', raio = 2): string[] {
  const obs: Hex = p.posicao_hex?.[id] ?? { q: 0, r: 0 };
  const out: string[] = [];
  for (let q = -8; q <= 8; q++) for (let r = -8; r <= 8; r++) { const h = { q, r }; if (hexDistance(obs, h) <= raio) out.push(hexKey(h)); }
  return out;
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "pov: hexesVisiveis" || echo nada
git pull --rebase --autostash origin main || true
git push