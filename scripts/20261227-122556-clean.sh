#!/usr/bin/env bash
# preclean-fila.sh — apaga os 20 arquivos da fila 47-59 (se existirem)
# Motivo: versão pré-existente (full) diverge da compacta → fila aborta em cmp.
# Após rodar, re-execute a fila tatico (21 markers) — recria tudo e commita.
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ"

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

N=0
for f in "${ARQUIVOS[@]}"; do
  if [ -f "$RAIZ/$f" ]; then
    echo "removendo: $f"
    rm -f "$RAIZ/$f"
    N=$((N + 1))
  fi
done

echo "OK: $N arquivo(s) removido(s)"
echo "Próximo: re-executar a fila tatico (21 markers) — cria os 20 compactos + commit"