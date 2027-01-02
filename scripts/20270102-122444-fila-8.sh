cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/presenca.ts <<'EOF'
export function msgPresenca(nomeQuem: string, nomeAlvo: string): string { return nomeQuem + ' sentiu a presença de ' + nomeAlvo + '.'; }
export function mudouPresenca(antes: boolean, agora: boolean): boolean { return !antes && agora; }
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "pov: presenca (msg)" || echo nada
git pull --rebase --autostash origin main || true
git push