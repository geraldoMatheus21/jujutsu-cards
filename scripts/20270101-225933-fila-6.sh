cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/mitigacao.ts || { echo "FALTA mitigacao $(pwd)"; ls -a; exit 1; }
grep -q 'automitigacaoAtiva' src/engine/mitigacao.ts && { echo 'JA: automitigacaoAtiva'; exit 0; }
cat >> src/engine/mitigacao.ts <<'EOF'

// ============================================================
// Slot 13 — EA > Alma e quebra da automitigação
// ============================================================
export const LIMIAR_ALMA_BAIXA_SEGMENTOS = 2;
export const LIMIAR_EA_CRITICO_PCT = 0.2;

export function automitigacaoAtiva(alma_segmentos: number, ea_atual: number, ea_max: number): boolean {
  if (alma_segmentos <= LIMIAR_ALMA_BAIXA_SEGMENTOS && ea_max > 0 && ea_atual / ea_max <= LIMIAR_EA_CRITICO_PCT) return false;
  return true;
}

export function absorverComEa(dano_bruto: number, ea_atual: number): { dano_restante: number; ea_restante: number; absorvido: number } {
  const absorvido = Math.max(0, Math.min(ea_atual, dano_bruto));
  return { dano_restante: Math.max(0, dano_bruto - absorvido), ea_restante: ea_atual - absorvido, absorvido };
}

// ============================================================
// Slot 11 — Esquiva
// ============================================================
export function aplicarEsquiva(dano_bruto: number, chance_esquiva: number, rng: () => number = Math.random): { dano: number; esquivou: boolean } {
  const c = Math.max(0, Math.min(0.95, chance_esquiva));
  const esquivou = rng() < c;
  return { dano: esquivou ? 0 : dano_bruto, esquivou };
}
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "mitigacao: slot 13 + esquiva (slot 11)" || echo nada
git pull --rebase --autostash origin main || true
git push