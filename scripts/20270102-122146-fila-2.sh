cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/focoAlvo.ts <<'EOF'
import type { PartidaEstado, IdJogador } from '../types/game';
export function alvoEmFoco(p: PartidaEstado): { id: IdJogador; nome: string } | null {
  const o = p.jogadores[p.oponente];
  if (!o || o.pv_atual <= 0) return null;
  return { id: p.oponente, nome: o.ficha.name };
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: focoAlvo (TopoArena)" || echo nada
git pull --rebase --autostash origin main || true
git push