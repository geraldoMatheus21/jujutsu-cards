cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/reacao.ts || { echo "FALTA reacao $(pwd)"; ls -a; exit 1; }
grep -q 'reacoesDaMao' src/engine/reacao.ts && { echo 'JA: reacoesDaMao'; exit 0; }
cat >> src/engine/reacao.ts <<'EOF'

// ============================================================
// Slot 07 — reação em duas etapas (pré-dano) + filtro pela mão
// ============================================================
export type EtapaReacao = 'pre_dano' | 'pos_dano';

export interface JanelaReacao {
  gatilho: GatilhoReacao;
  dano_bruto: number;
  etapa: EtapaReacao;
}

export function abrirJanelaPreDano(gatilho: GatilhoReacao, dano_bruto: number): JanelaReacao {
  return { gatilho, dano_bruto, etapa: 'pre_dano' };
}

/** Só as cartas da mão que satisfazem custo e gatilho (Slot 07). */
export const reacoesDaMao = (mao: CartaReacao[], ctx: ContextoReacao): CartaReacaoResolvida[] =>
  listarReacoesValidas(mao, ctx).filter((r) => r.pode_usar);
EOF
git checkout -- .github/workflows || true
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "reacao: janela pre-dano + reacoesDaMao (slot 07)" || echo nada
git pull --rebase --autostash origin main || true
git push