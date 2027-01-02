cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/dominioSimples.ts || { echo "FALTA dominioSimples $(pwd)"; exit 1; }
cat >> src/engine/dominioSimples.ts <<'EOF'

export function liberarSaque(ds: DominioSimplesEstado, casas = 5): { ok: boolean; casas: number } {
  if (!ds.ativo || ds.carga < 1) return { ok: false, casas: 0 };
  return { ok: true, casas: Math.min(5, casas) };
}

export function dominioSimplesNativo(tecnicasBarreira: number, novoEstiloSombra: boolean): boolean {
  return novoEstiloSombra || tecnicasBarreira >= 2;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "dominioSimples: saque + acesso" || echo nada
git pull --rebase --autostash origin main || true
git push