#!/usr/bin/env bash
# task-22-write.sh — cria docs/documentacao.md
set -euo pipefail

echo "==> task-22-write: docs/documentacao.md"

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
FILE="$RAIZ/docs/documentacao.md"

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

cat > "$TMP" <<'EOF'
# Documentação — Jujutsu Cards

Estado atual do projeto (após tasks 1–20).

## Visão geral

Jogo de cartas em React + TypeScript baseado em Jujutsu Kaisen. Cada feiticeiro é uma ficha JSON com 11 slots + extensões; um deck de cartas é distribuído nos turnos; o motor aplica fórmulas de mitigação, switch de EA, contadores e efeitos de skill.

- **Stack:** React + TypeScript (Vite assumido), sem dependências além do React.
- **Dados:** JSON puro (`data/`).
- **Motor:** TypeScript puro em `src/engine/` (funções exportadas, sem estado global mutável).
- **UI:** 2 componentes (`src/components/`).

## Estrutura de pastas
