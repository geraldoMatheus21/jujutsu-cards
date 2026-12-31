#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
npm ci --no-audit --no-fund || npm install --no-audit --no-fund
npm run build
for pat in 'cartasCondicaoDoRules' 'condCards' 'ativarC' 'condMods' 'reducao_dano_recebido'; do
  if grep -qF "$pat" src/components/ArenaCombateTatico.tsx src/engine/acao.ts src/engine/condicaoRules.ts 2>/dev/null; then echo "OK: $pat"; else echo "FALTA: $pat"; fi
done