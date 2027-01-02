cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/posicionamento.ts || { echo "FALTA posicionamento $(pwd)"; ls -a; exit 1; }
grep -q 'custoMovimentoTerreno' src/engine/posicionamento.ts && { echo 'JA: custoMovimentoTerreno'; exit 0; }
cat >> src/engine/posicionamento.ts <<'EOF'

// ============================================================
// Slot 11 — Esquiva e mobilidade no hex
// ============================================================
export function custoMovimentoTerreno(terreno: string, base = 1): number {
  if (terreno === 'risco') return base + 1;
  if (terreno === 'cobertura') return base + 1;
  return base;
}

export function chanceEsquivaTotal(modificador_esquiva: number): number {
  return Math.max(0, Math.min(0.9, modificador_esquiva));
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "posicionamento: custo terreno + esquiva (slot 11)" || echo nada
git pull --rebase --autostash origin main || true
git push