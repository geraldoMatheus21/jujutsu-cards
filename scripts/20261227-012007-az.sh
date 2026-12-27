#!/usr/bin/env bash
# task-fix-wf-git-identity-write.sh (v2 — robusto, com post-check)
set -euo pipefail

echo "==> task-fix-wf-git-identity-write v2"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

WF=""
for f in "$RAIZ/.github/workflows"/*.yml "$RAIZ/.github/workflows"/*.yaml; do
  [ -f "$f" ] || continue
  if grep -qF 'name: maquinario executar' "$f"; then WF="$f"; break; fi
done
[ -n "$WF" ] || { echo "ERRO: workflow 'maquinario executar' não encontrado" >&2; exit 1; }
echo "Workflow: $WF"

echo ""
echo "== git log (últimos 10) =="
git -C "$RAIZ" log --oneline -10 || true
echo "total commits: $(git -C "$RAIZ" rev-list --count HEAD 2>/dev/null || echo '?')"

echo ""
echo "== workflow atual (step Executar) =="
awk '
  /- name: Executar/ { in_step=1 }
  in_step { print }
  in_step && /^      - name: / && !/Executar/ { in_step=0 }
' "$WF"

if awk '
  /- name: Executar/ { in_step = 1 }
  in_step && /git config user\.name "maquinario"/ { found = 1; exit }
  END { exit (found ? 0 : 1) }
' "$WF"; then
  echo ""
  echo "SKIP: já patcheado"
  exit 0
fi

if ! grep -qF 'run: ./.maquinario/conector/maquinario.sh executar' "$WF"; then
  echo "ERRO: linha run executar não encontrada em $WF" >&2
  exit 1
fi

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

awk '
  /run: \.\/\.maquinario\/conector\/maquinario\.sh executar/ {
    match($0, /^[[:space:]]*/)
    indent = substr($0, 1, RLENGTH)
    print indent "run: |"
    print indent "  git config user.name \"maquinario\""
    print indent "  git config user.email \"maquinario@users.noreply.github.com\""
    print indent "  ./.maquinario/conector/maquinario.sh executar"
    next
  }
  { print }
' "$WF" > "$TMP"

if cmp -s "$TMP" "$WF"; then
  echo "ERRO: awk não fez mudança — verificar indentação do workflow" >&2
  exit 1
fi

cp "$TMP" "$WF"
echo ""
echo "OK: $WF patcheado"

if ! awk '
  /- name: Executar/ { in_step = 1 }
  in_step && /git config user\.name "maquinario"/ { found = 1; exit }
  END { exit (found ? 0 : 1) }
' "$WF"; then
  echo "ERRO: post-check falhou — patch não ficou no arquivo" >&2
  exit 1
fi
echo "POST-CHECK OK"
echo ""
echo "PRÓXIMO: aguardar auto-commit do workflow, depois rodar verify-wf-fix.sh"