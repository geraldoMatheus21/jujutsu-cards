cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/esquiva.ts <<'EOF'
import { aplicarEsquiva } from './mitigacao';
export function resolverEsquiva(dano: number, chance: number, rng: () => number = Math.random): number {
  return aplicarEsquiva(dano, chance, rng).dano;
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "esquiva: helper resolverEsquiva" || echo nada
git pull --rebase --autostash origin main || true
git push