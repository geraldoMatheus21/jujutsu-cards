cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/barreiraV2.ts || { echo "FALTA barreiraV2 $(pwd)"; exit 1; }
cat >> src/engine/barreiraV2.ts <<'EOF'

export function nativasDeBarreira(tecnicasBarreira: number): TipoBarreira[] {
  const out: TipoBarreira[] = [];
  if (tecnicasBarreira >= 4) out.push('cortina');
  if (tecnicasBarreira >= 2) out.push('bloqueio_ea');
  if (tecnicasBarreira >= 1) out.push('bloqueio_fisico');
  return out;
}

export interface BarreiraV2 { tipo: TipoBarreira; casca?: CascaDirecional; hp_max: number; hp_atual: number; ativa: boolean; nivel: number }

export function criarBarreiraV2(tipo: TipoBarreira, hpBase: number, nivel: number, casca?: CascaDirecional): BarreiraV2 {
  const hp = hpBase * hpMultBarreira(nivel);
  return { tipo, casca, hp_max: hp, hp_atual: hp, ativa: true, nivel };
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "barreiraV2: nativas + criarBarreiraV2" || echo nada
git pull --rebase --autostash origin main || true
git push