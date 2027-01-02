cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/replayResumo.ts <<'EOF'
import type { SnapshotReplay } from './replaySnapshot';
export function resumoSnapshot(s: SnapshotReplay): string {
  return 'T' + s.turno + ' · alma ' + s.alma.p1 + '/' + s.alma.p2 + ' · mov ' + s.pontos_movimento;
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "replay: resumoSnapshot" || echo nada
git pull --rebase --autostash origin main || true
git push