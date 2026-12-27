#!/usr/bin/env bash
# queue-batch.sh — workaround para o bug CRLF da Fila.
# Embute 20 blocos (19 tasks + 1 commit) e roda em sequência de dentro de 1 script único.
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
PREFIX=".tmp-qbatch-$$"
BUNDLE="$RAIZ/scripts/$PREFIX-bundle.txt"

cleanup() {
  rm -f "$RAIZ/scripts/$PREFIX"*.sh "$BUNDLE"
}
trap cleanup EXIT

mkdir -p "$RAIZ/scripts"

cat > "$BUNDLE" <<'BUNDLE_END_MARKER'
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-01.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 01 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-02.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 02 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-03.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 03 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-04.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 04 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-05.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 05 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-06.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 06 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-07.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 07 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-08.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 08 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-09.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 09 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-10.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 10 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-11.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 11 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-12.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 12 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-13.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 13 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-14.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 14 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-15.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 15 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-16.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 16 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-17.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 17 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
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
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
F="$RAIZ/docs/queue-test/task-19.txt"
T="$(mktemp)"; trap 'rm -f "$T"' EXIT
cat > "$T" <<'EOF'
task 19 ok
EOF
if [ -e "$F" ]; then
  if cmp -s "$T" "$F"; then echo "SKIP: $F"; exit 0; fi
  echo "ERRO: $F diverge" >&2; diff -u "$F" "$T" >&2 || true; exit 1
fi
mkdir -p "$(dirname "$F")"; cp "$T" "$F"; echo "OK: $F"
@@@CUT@@@
#!/usr/bin/env bash
set -euo pipefail
echo "==> queue-batch commit (19 arquivos)"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH'" >&2
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19; do
  F="docs/queue-test/task-$i.txt"
  [ -f "$F" ] || { echo "ERRO: falta $F" >&2; exit 1; }
  git add "$F"
done
if git diff --cached --quiet; then echo "SKIP: nada pra commitar"; exit 0; fi
git commit -m "chore(test): queue-batch — 19 arquivos de teste"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH"
BUNDLE_END_MARKER

tr -d '\r' < "$BUNDLE" > "$BUNDLE.lf"
mv "$BUNDLE.lf" "$BUNDLE"

awk -v p="$PREFIX" '
  BEGIN { n = 0 }
  /^@@@CUT@@@$/ { n++; next }
  { f = p "-" n ".sh"; print > f }
' "$BUNDLE"

LAST=0
for i in 0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19; do
  F="$RAIZ/scripts/${PREFIX}-${i}.sh"
  if [ ! -f "$F" ]; then continue; fi
  LAST=$((i + 1))
  echo "===== slot $LAST ====="
  if ! bash "$F"; then
    echo "ERRO: slot $LAST falhou" >&2
    exit 1
  fi
done

echo "OK: $LAST slots executados"