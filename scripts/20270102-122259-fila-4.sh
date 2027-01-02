cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -d src/engine || exit 1
cat > src/engine/kokusen.ts <<'EOF'
export function probKokusenDe(atributo: number): number { return Math.max(0, Math.min(1, atributo / 20)); }
export function rolarKokusen(prob: number, rng: () => number = Math.random): boolean { return rng() < prob; }
EOF
git add -A
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "kokusen: prob por atributo" || echo nada
git pull --rebase --autostash origin main || true
git push