#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
ok=1
for pat in 'executarTurnoTatico(deps,partida,i,seeds,rng)' 'const[ultimo,setUltimo]' 'getShikigamisSeed().tokens' 'onAvancar=' 'vezCpu' 'toggleSwitch('; do
  if grep -qF "$pat" src/components/ArenaCombateTatico.tsx src/App.tsx 2>/dev/null; then echo "OK: $pat"; else echo "FALTA: $pat"; ok=0; fi
done
[ "$ok" = 1 ] || exit 1
echo "CHECK OK"