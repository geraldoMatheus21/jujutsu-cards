#!/usr/bin/env bash
# task-fix-wf-git-identity-write.sh — adiciona git config na step "Executar" do workflow
set -euo pipefail

echo "==> task-fix-wf-git-identity-write: workflow +git config na step Executar"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

# Localizar o workflow pelo nome
WF=""
for f in "$RAIZ/.github/workflows"/*.yml "$RAIZ/.github/workflows"/*.yaml; do
  [ -f "$f" ] || continue
  if grep -qF 'name: maquinario executar' "$f"; then
    WF="$f"
    break
  fi
done

[ -n "$WF" ] || { echo "ERRO: nenhum workflow com 'name: maquinario executar' em .github/workflows/" >&2; exit 1; }
echo "Workflow: $WF"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

# 1) Já patcheado? (git config dentro da step "Executar")
if awk '
  /- name: Executar/ { in_step = 1 }
  in_step && /git config user\.name "maquinario"/ { print "PATCHED"; exit }
' "$WF" | grep -q PATCHED; then
  echo "SKIP: $WF já tem git config na step Executar"
  exit 0
fi

# 2) Padrão original existe?
if ! grep -qF 'run: ./.maquinario/conector/maquinario.sh executar' "$WF"; then
  echo "ERRO: linha 'run: ./.maquinario/conector/maquinario.sh executar' não encontrada em $WF" >&2
  exit 1
fi

# 3) Transformação: substitui a linha run: por bloco run: | com git config + chamada
awk '
  /^        run: \.\/\.maquinario\/conector\/maquinario\.sh executar$/ {
    print "        run: |"
    print "          git config user.name \"maquinario\""
    print "          git config user.email \"maquinario@users.noreply.github.com\""
    print "          ./.maquinario/conector/maquinario.sh executar"
    next
  }
  { print }
' "$WF" > "$TMP"

if cmp -s "$TMP" "$WF"; then
  echo "SKIP: $WF já está idêntico (nada a mudar)"
  exit 0
fi

cp "$TMP" "$WF"
echo "OK: $WF patcheado"
echo ""
echo "PRÓXIMO: a step 'Commit do resultado' auto-commita via 'git add -A'."
echo "Após sucesso: re-rodar queue-batch-simple.sh (os 19 arquivos + commit)."