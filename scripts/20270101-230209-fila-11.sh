cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/barreiraEncomendada.ts || { echo "FALTA barreira $(pwd)"; ls -a; exit 1; }
grep -q 'eventoQuebraBarreira' src/engine/barreiraEncomendada.ts && { echo 'JA: eventoQuebraBarreira'; exit 0; }
cat >> src/engine/barreiraEncomendada.ts <<'EOF'

// ============================================================
// Slot 08 — evento ao_quebrar_barreira
// ============================================================
export interface EventoQuebraBarreira {
  tipo: 'ao_quebrar_barreira';
  criada_por: string;
  hp_max: number;
}

export function eventoQuebraBarreira(r: AplicarDanoResult): EventoQuebraBarreira | null {
  if (!r.quebrada) return null;
  return { tipo: 'ao_quebrar_barreira', criada_por: r.barreira.criada_por, hp_max: r.barreira.hp_max };
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "barreira: evento ao_quebrar_barreira (slot 08)" || echo nada
git pull --rebase --autostash origin main || true
git push