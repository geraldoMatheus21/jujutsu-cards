cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; mkdir -p docs
cat >> docs/teste-arena.md <<'EOF'

## Panorama do que falta testar (2027-01-02)
- [ ] vitest full (contar suites novas)
- [ ] Arena: layout 3 zonas, topo, coluna, docks, zoom, destaque, clique
- [ ] POV: visao/presenca
- [ ] 22 fichas no select
- [ ] ligacoes pendentes (botIa/App/replayExport)
- [ ] 9 falhas pre-existentes
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "docs: panorama de teste" || echo nada
git pull --rebase --autostash origin main || true
git push