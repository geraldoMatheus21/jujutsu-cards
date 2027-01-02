cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/hexGrid.ts || { echo "FALTA hexGrid $(pwd)"; ls -a; exit 1; }
grep -q 'hexBordaAleatorio' src/engine/hexGrid.ts && { echo 'JA: hexBordaAleatorio'; exit 0; }
cat >> src/engine/hexGrid.ts <<'EOF'

// ============================================================
// Slots 24/26/28 — borda, POV, Cortina
// ============================================================
export function hexBorda(raio: number): Hex[] { return hexRing({ q: 0, r: 0 }, raio); }

export function hexBordaAleatorio(raio: number, rng: () => number = Math.random): Hex {
  const b = hexBorda(raio);
  return b[Math.floor(rng() * b.length)] ?? { q: 0, r: 0 };
}

export function dentroDoPov(observador: Hex, alvo: Hex, raio_visao: number, bloqueados: Set<string> = new Set()): boolean {
  return hexDistance(observador, alvo) <= raio_visao && hexLoS(observador, alvo, bloqueados);
}

export interface Cortina { centro: Hex; raio: number; ativa: boolean }
export function dentroDaCortina(c: Cortina, h: Hex): boolean { return c.ativa && hexDistance(c.centro, h) <= c.raio; }
export function cortinaOculta(c: Cortina | null | undefined, origem: Hex, destino: Hex): boolean {
  if (!c || !c.ativa) return false;
  return dentroDaCortina(c, origem) !== dentroDaCortina(c, destino);
}

export function assinaturaEaZero(nome: string): boolean { return nome.toLowerCase().includes('maki'); }
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "hexGrid: borda, POV, Cortina (slots 24,26,28)" || echo nada
git pull --rebase --autostash origin main || true
git push