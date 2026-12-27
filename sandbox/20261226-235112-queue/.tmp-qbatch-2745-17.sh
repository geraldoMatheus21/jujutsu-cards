#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-18.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 18 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
