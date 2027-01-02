cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/turno.ts || { echo "FALTA turno $(pwd)"; ls -a; exit 1; }
grep -q 'pontosMovimentoDoTurno' src/engine/turno.ts && { echo 'JA: pontosMovimentoDoTurno'; exit 0; }
cat >> src/engine/turno.ts <<'EOF'

// ============================================================
// Cadência de movimento 3-3-3-5 (Slot 09)
// ============================================================
export const CICLO_MOVIMENTO: readonly number[] = [3, 3, 3, 5];

export function pontosMovimentoDoTurno(turno: number): number {
  const t = Math.max(1, Math.floor(turno));
  return CICLO_MOVIMENTO[(t - 1) % 4];
}

export function consumirPontosMovimento(partida: PartidaEstado, custo = 1): PartidaEstado {
  const atual = partida.pontos_movimento ?? pontosMovimentoDoTurno(partida.turno_atual);
  return { ...partida, pontos_movimento: Math.max(0, atual - Math.max(0, custo)) };
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "turno: ciclo movimento 3-3-3-5 (slot 09)" || echo nada
git pull --rebase --autostash origin main || true
git push