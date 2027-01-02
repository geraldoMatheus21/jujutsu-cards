cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/deckOptions.ts || { echo "FALTA deckOptions $(pwd)"; ls -a; exit 1; }
cat > src/engine/deckOptions.ts <<'EOF'
import type { Carta } from './deck';
import { buildCartasDistribuiveis } from './deckBuilder';

export interface DeckOption { id: string; nome: string; cartas: Carta[] }

export const ARCOS_CANONICOS = [
  'Morte do Feto Amaldiçoado',
  'Incidente de Shibuya',
  'Jogo do Abate',
  'Limite Infinito',
] as const;

export function decksDisponiveis(): DeckOption[] {
  const todas = buildCartasDistribuiveis();
  const base: DeckOption = { id: 'todas', nome: `Todas (${todas.length})`, cartas: todas };
  const porArco: DeckOption[] = ARCOS_CANONICOS.map((nome, i) => {
    const cartas = todas.filter((c) => {
      const e = (c.efeito ?? {}) as Record<string, unknown>;
      const a = e.arc ?? e.arco;
      return a === undefined || a === nome;
    });
    return { id: `arco-${i + 1}`, nome, cartas };
  });
  return [base, ...porArco];
}

export function sortearDeck(_excluirId?: string, rng: () => number = Math.random): DeckOption {
  const todas = decksDisponiveis();
  return todas[Math.floor(rng() * todas.length)] ?? todas[0];
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "deckOptions: decks por arco (slot 17)" || echo nada
git pull --rebase --autostash origin main || true
git push