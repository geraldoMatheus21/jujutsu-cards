cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f README.md || exit 1
cat >> README.md <<'EOF'

## Bloco 4 (47-60)
botPov, botHeuristicas, replaySnapshot, bootValidacao, auditoria, helpers de ligacao, testes e docs.
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "README: bloco 4" || echo nada
git pull --rebase --autostash origin main || true
git push