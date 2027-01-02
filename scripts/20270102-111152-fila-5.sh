cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"; test -f package.json || { echo "FALTA package.json $(pwd)"; ls -a; exit 1; }
npm ci --no-audit --no-fund >/dev/null 2>&1 || npm install --no-audit --no-fund >/dev/null 2>&1
npm run build > /tmp/b.log 2>&1 || { echo "BUILD FALHOU"; tail -40 /tmp/b.log; exit 0; }
echo "build exit=0"; tail -5 /tmp/b.log