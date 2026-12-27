#!/usr/bin/env bash
# preclean-fila-rastreados.sh — remove do índice os 20 arquivos da fila
# (se estiverem rastreados/commitados em runs anteriores) e commita a remoção.
# Motivo: auto-commit do workflow (`git add -A && git commit`) pegou versões
# anteriores (full). O `actions/checkout` do próximo run restaura do HEAD se
# não houver `git rm` + commit agora. Depois desse script, a fila roda do zero.
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[ "$BRANCH" = "main" ] || echo "AVISO: branch '$BRANCH'" >&2

ARQUIVOS=(
  "src/engine/reacao.ts"
  "src/engine/condicao.ts"
  "src/engine/skillsEspeciaisGojo.ts"
  "src/engine/skillsEspeciaisNanami.ts"
  "src/engine/skillsEspeciaisMegumiNobara.ts"
  "src/engine/skillsEspeciais.ts"
  "src/engine/integradorTatico.ts"
  "src/components/ReguaDistancia.tsx"
  "src/components/ModalReacao.tsx"
  "src/components/PainelShikigami.tsx"
  "src/components/FeedbackRecurso.tsx"
  "src/engine/botIa.ts"
  "src/engine/botIaFallbacks.ts"
  "src/engine/replayExport.ts"
  "src/engine/replayPlayer.ts"
  "src/components/ArenaCombateTatico.tsx"
  "src/engine/tests/tatico.test.ts"
  "src/engine/tests/tatico-b.test.ts"
  "docs/consolidado-59.md"
  "src/components/ModalFimPartida.tsx"
)

echo "==> preclean-fila-rastreados"
N_REM=0
for f in "${ARQUIVOS[@]}"; do
  if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
    git rm -f "$f" >/dev/null
    echo "git rm: $f"
    N_REM=$((N_REM + 1))
  elif [ -f "$RAIZ/$f" ]; then
    rm -f "$RAIZ/$f"
    echo "rm (untracked): $f"
  fi
done

if [ "$N_REM" -eq 0 ] && git diff --cached --quiet; then
  echo "SKIP: nada rastreado a remover (ou já removido em run anterior)"
  exit 0
fi

git commit -m "chore(clean): remove versões anteriores dos arquivos da fila 47-59 (para recriação pela fila)"
echo "OK: commit $(git rev-parse --short HEAD) @ $BRANCH (removidos do índice: $N_REM)"