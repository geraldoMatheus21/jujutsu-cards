#!/usr/bin/env bash
cd "${GITHUB_WORKSPACE:-$(pwd)}" || exit 1 # x
grep -q 'setUltimo' src/components/ArenaCombateTatico.tsx || perl -0pi -e 's/\Qconst[cursor,setCursor]=useState<ReplayCursor|null>(()=>replay_payload?criarCursor(replay_payload):null);\E/$&\nconst[ultimo,setUltimo]=useState<{ok:boolean;motivo?:string}|null>(null);/' src/components/ArenaCombateTatico.tsx # x
echo OK-da-2 # x