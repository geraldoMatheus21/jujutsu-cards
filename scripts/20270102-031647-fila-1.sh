cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src || { echo "FALTA src $(pwd)"; exit 1; }
cat > src/engine/barreiraV2.ts <<'EOF'
/**
 * Barreiras v2 — 4 tipos + escala de HP por nível (Cadastro de Feiticeiros).
 */
export type TipoBarreira = 'cortina' | 'bloqueio_ea' | 'bloqueio_fisico' | 'direcional';
export type CascaDirecional = 'prender' | 'proteger';

export const ESCALA_HP_BARREIRA: Record<number, number> = { 1: 1, 2: 1.5, 3: 2, 4: 2.5, 5: 3, 6: 5 };

export function hpMultBarreira(nivel: number): number {
  const n = Math.max(1, Math.min(6, Math.floor(nivel)));
  return ESCALA_HP_BARREIRA[n] ?? 1;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "barreiraV2: tipos + escala hp" || echo nada
git pull --rebase --autostash origin main || true
git push