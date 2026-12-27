#!/usr/bin/env bash
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

criar_task() {
  local n="$1"
  local F="$RAIZ/docs/queue-test/task-$n.txt"
  local T
  T="$(mktemp)"
  printf 'task %s ok\n' "$n" > "$T"
  if [ -e "$F" ]; then
    if cmp -s "$T" "$F"; then echo "SKIP: $F"; rm -f "$T"; return 0; fi
    echo "ERRO: $F diverge" >&2
    diff -u "$F" "$T" >&2 || true
    rm -f "$T"
    return 1
  fi
  mkdir -p "$(dirname "$F")"
  cp "$T" "$F"
  rm -f "$T"
  echo "OK: $F"
}

for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19; do
  criar_task "$n"
done

cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH'" >&2
for n in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19; do
  git add "docs/queue-test/task-$n.txt"
done
if git diff --cached --quiet; then echo "SKIP: nada pra commitar"; exit 0; fi
git commit -m "chore(test): queue-batch — 19 arquivos de teste"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"