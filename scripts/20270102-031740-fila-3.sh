cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/barreiraV2.ts || { echo "FALTA barreiraV2 $(pwd)"; exit 1; }
cat >> src/engine/barreiraV2.ts <<'EOF'

export function bloqueiaEa(b: BarreiraV2): boolean {
  return b.ativa && (b.tipo === 'bloqueio_ea' || b.tipo === 'bloqueio_fisico' || b.tipo === 'cortina');
}

export function bloqueiaFisico(b: BarreiraV2): boolean {
  return b.ativa && (b.tipo === 'bloqueio_fisico' || b.tipo === 'direcional');
}

export function barreiraEncomendada(tipo: TipoBarreira, hpBase: number, nivel: number): BarreiraV2 {
  return criarBarreiraV2(tipo, hpBase, nivel);
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "barreiraV2: bloqueios + encomendada" || echo nada
git pull --rebase --autostash origin main || true
git push