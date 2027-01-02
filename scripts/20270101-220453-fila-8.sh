cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f package.json || { echo "FALTA package.json $(pwd)"; ls -a; exit 1; }
npm ci --no-audit --no-fund >/dev/null 2>&1 || npm install --no-audit --no-fund >/dev/null 2>&1
npm run build > /tmp/b.log 2>&1; echo "build exit=$?"; tail -25 /tmp/b.log
npx vitest run > /tmp/v.log 2>&1; echo "vitest exit=$?"; grep -E "Test Files|Tests |FAIL" /tmp/v.log | head -20