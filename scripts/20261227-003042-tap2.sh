#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"

echo "== 1) git log (últimos 5) =="
git log -5 --oneline

echo ""
echo "== 2) workflow: git config dentro de Executar? =="
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  if grep -qF 'name: maquinario executar' "$f"; then
    echo "workflow: $f"
    awk '
      /- name: Executar/ { in_step=1 }
      in_step && /git config user\.name/ { print "  PATCH OK: git config na step Executar"; found=1 }
      in_step && /^      - name: / && !/Executar/ { in_step=0 }
      END { if (!found) print "  PATCH AUSENTE: rodar task-fix-wf-git-identity-write.sh" }
    ' "$f"
  fi
done

echo ""
echo "OK"