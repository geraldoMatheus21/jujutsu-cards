cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/mitigacao.ts || { echo "FALTA mitigacao $(pwd)"; ls -a; exit 1; }
grep -q 'rolarDadoPotencia' src/engine/mitigacao.ts && { echo 'JA: rolarDadoPotencia'; exit 0; }
cat >> src/engine/mitigacao.ts <<'EOF'

// ============================================================
// Dado de potência por grau (Slot 04)
// ============================================================
export interface DadoPotencia { faces: number; pct_min: number; pct_max: number }

export function dadoPotenciaDoGrau(grau: string): DadoPotencia {
  const g = (rulesGlobal as any)?.dado_potencia?.graus?.[grau];
  if (g && typeof g.faces === 'number') return g as DadoPotencia;
  return { faces: 6, pct_min: 0.6, pct_max: 1.1 };
}

export function rolarDadoPotencia(grau: string, rng: () => number = Math.random): { face: number; faces: number; pct: number } {
  const d = dadoPotenciaDoGrau(grau);
  const face = Math.min(d.faces, Math.max(1, Math.floor(rng() * d.faces) + 1));
  const pct = d.pct_min + ((face - 1) / Math.max(1, d.faces - 1)) * (d.pct_max - d.pct_min);
  return { face, faces: d.faces, pct: Math.round(pct * 100) / 100 };
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "mitigacao: rolarDadoPotencia (slot 04)" || echo nada
git pull --rebase --autostash origin main || true
git push