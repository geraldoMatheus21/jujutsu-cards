#!/usr/bin/env bash
cd "${GITHUB_WORKSPACE:-$(pwd)}" || exit 1 # x
grep -q executarTurnoTatico src/components/ArenaCombateTatico.tsx || perl -0pi -e 's/executarInicioTurnoTatico,//;s/executarFimTurnoTatico,//;s/import\{executarAcaoTatico,/import{executarAcaoTatico,executarTurnoTatico,/' src/components/ArenaCombateTatico.tsx # x
echo OK-da-1 # x