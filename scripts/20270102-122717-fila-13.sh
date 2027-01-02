cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d docs || mkdir -p docs
cat >> docs/hex-grid.md <<'EOF'

## Wireframe helpers (29-46)
- alcanceHex.ts: hexesEmAlcance, hexesComLoS, previaVetor
- cliqueHex.ts: podeClicarHex, hexValidoParaMover
- visaoPov.ts: hexesVisiveis
- hexGrid: hexBorda, hexBordaAleatorio, dentroDoPov, Cortina, dentroDaCortina, cortinaOculta, assinaturaEaZero
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "docs: hex-grid wireframe helpers" || echo nada
git pull --rebase --autostash origin main || true
git push