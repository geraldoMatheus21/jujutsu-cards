#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
for pat in 'setAgiu' 'onReiniciar' '_cme' 'Math.max(0, atacante.ea_atual - custo)' 'setCursor(replay_payload?criarCursor(replay_payload):null)}}'; do
  if grep -qF "$pat" src/components/ArenaCombateTatico.tsx src/engine/acao.ts 2>/dev/null; then echo "OK: $pat"; else echo "FALTA: $pat"; fi
done