#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
grep -nE 'posicao_hex|mapaHex|TabuleiroHex' src/types/game.ts src/engine/partida.ts src/components/ArenaCombateTatico.tsx | head -12