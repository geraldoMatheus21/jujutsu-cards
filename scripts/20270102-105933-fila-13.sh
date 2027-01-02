cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/alcanceHex.ts <<'EOF'
import { hexDistance, hexLine, hexKey, type Hex } from './hexGrid';

/** Slot 36 — destaque de alcance, LoS e previa de vetor */
export function hexesEmAlcance(origem: Hex, alcance: number): Hex[] {
  const out: Hex[] = [];
  for (let q = -alcance; q <= alcance; q++) for (let r = -alcance; r <= alcance; r++) {
    const h = { q: origem.q + q, r: origem.r + r };
    if (hexDistance(origem, h) <= alcance) out.push(h);
  }
  return out;
}

export function hexesComLoS(origem: Hex, alcance: number, bloqueados: Set<string>): Hex[] {
  return hexesEmAlcance(origem, alcance).filter((h) => hexLine(origem, h).every((x) => !bloqueados.has(hexKey(x)) || hexKey(x) === hexKey(origem)));
}

export function previaVetor(a: Hex, b: Hex, casas: number): Hex[] {
  const linha = hexLine(a, b).slice(1, 1 + casas);
  return linha;
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "wireframe: alcanceHex LoS+vetor (slot 36)" || echo nada
git pull --rebase --autostash origin main || true
git push