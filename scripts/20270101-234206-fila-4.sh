cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/deckBuilder.ts || { echo "FALTA deckBuilder $(pwd)"; ls -a; exit 1; }
grep -q 'buildDeckFeiticeiros' src/engine/deckBuilder.ts && { echo 'JA: buildDeckFeiticeiros'; exit 0; }
cat >> src/engine/deckBuilder.ts <<'EOF'

// ============================================================
// Slot 18 — Deck de Feiticeiros x Baralho Esporádico
// ============================================================
export function buildDeckFeiticeiros(): Carta[] {
  return buildCartasDistribuiveis().filter((c) => c.tipo === 'arte_marcial');
}

export function buildBaralhoEsporadico(): Carta[] {
  return buildCartasDistribuiveis().filter((c) => c.tipo !== 'arte_marcial');
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "deckBuilder: feiticeiros x esporadico (slot 18)" || echo nada
git pull --rebase --autostash origin main || true
git push