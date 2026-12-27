#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
echo "RAIZ=$RAIZ"
echo "cwd=$(pwd)"
echo ""
echo "== ls $RAIZ/scripts =="
ls -la "$RAIZ/scripts" 2>/dev/null || echo "(não existe)"
echo ""
echo "== ls $(pwd)/scripts =="
ls -la "$(pwd)/scripts" 2>/dev/null || echo "(não existe)"