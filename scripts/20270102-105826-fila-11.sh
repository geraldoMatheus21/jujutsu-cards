cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/components || exit 1
cat > src/components/PaletaWireframe.ts <<'EOF'
/** Slot 46 — badges cromaticos: Alma, EA, Barreira, Cortina */
export const CORES_ALMA = ['#ef4444', '#f59e0b', '#84cc16', '#22c55e'] as const;
export const CORES_EA_PURA = '#00bcd4';
export const CORES_EA_TECNICA = '#6d28d9';
export const CORES_BARREIRA_4 = ['#9ca3af', '#6b7280', '#4b5563', '#374151'] as const;
export const COR_CORTINA = '#4b5563';

export function corAlma(segmentos: number): string { return CORES_ALMA[Math.max(0, Math.min(3, Math.round(segmentos) - 1))] ?? CORES_ALMA[0]; }
export function corEa(tecnica = false): string { return tecnica ? CORES_EA_TECNICA : CORES_EA_PURA; }
export function corBarreiraTom(tom: number): string { return CORES_BARREIRA_4[Math.max(0, Math.min(3, tom))] ?? CORES_BARREIRA_4[0]; }
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: PaletaWireframe badges (slot 46)" || echo nada
git pull --rebase --autostash origin main || true
git push