cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/dominioHelper.ts <<'EOF'
import type { JogadorEstado } from '../types/game';
import { segmentosAlma } from '../types/game';
import { podeExpandirDominio } from './dominio';
export function podeDominar(j: JogadorEstado): { ok: boolean; motivo?: string } {
  return podeExpandirDominio(segmentosAlma(j.pv_atual, j.pv_max), j.ea_atual, j.ea_max, false);
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dominio: helper podeDominar" || echo nada
git pull --rebase --autostash origin main || true
git push