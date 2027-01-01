#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
grep -nE 'decksDisponiveis|sortearDeck|modo_inicial=\{modoJogo\}|mapaHex,setMapaHex' src/App.tsx src/components/ArenaCombateTatico.tsx | head -10