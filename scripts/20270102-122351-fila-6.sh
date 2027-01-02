cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f src/engine/acao.ts || exit 1
grep -q 'aplicarAutomitigacao' src/engine/acao.ts && { echo JA; exit 0; }
cat >> src/engine/acao.ts <<'EOF'

export function aplicarAutomitigacao(alvo: JogadorEstado): boolean {
  return automitigacaoAtiva(alvo.alma_segmentos ?? 4, alvo.ea_atual, alvo.ea_max);
}
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "acao: helper aplicarAutomitigacao" || echo nada
git pull --rebase --autostash origin main || true
git push