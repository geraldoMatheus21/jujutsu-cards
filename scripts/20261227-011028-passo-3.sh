#!/usr/bin/env bash
# verify-wf-fix.sh — confirma patch do workflow + último commit
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"

echo "== 1) git log (últimos 5) =="
git log -5 --oneline

echo ""
echo "== 2) workflow: git config dentro da step Executar? =="
FOUND_WF=0
FOUND_PATCH=0
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  if grep -qF 'name: maquinario executar' "$f"; then
    FOUND_WF=1
    echo "workflow: $f"
    awk '
      /- name: Executar/ { in_step=1 }
      in_step && /git config user\.name/ { print "  PATCH OK: git config na step Executar"; found=1 }
      in_step && /^      - name: / && !/Executar/ { in_step=0 }
      END { if (!found) print "  PATCH AUSENTE: rodar task-fix-wf-git-identity-write.sh" }
    ' "$f"
    if awk '
      /- name: Executar/ { in_step=1 }
      in_step && /git config user\.name/ { exit 0 }
      END { exit 1 }
    ' "$f"; then
      FOUND_PATCH=1
    fi
  fi
done

echo ""
if [ "$FOUND_WF" -eq 0 ]; then
  echo "VEREDITO: workflow 'maquinario executar' não encontrado em .github/workflows/"
  exit 1
fi
if [ "$FOUND_PATCH" -eq 1 ]; then
  echo "VEREDITO: PATCH OK — pode rodar queue-batch-simple.sh"
else
  echo "VEREDITO: PATCH AUSENTE — rodar task-fix-wf-git-identity-write.sh primeiro"
  exit 1
fi

echo ""
echo "OK"