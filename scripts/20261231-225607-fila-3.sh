#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
node -e "const r=require('./data/config/rules-global.json');const a=(r.cartas&&r.cartas.artes_marciais&&r.cartas.artes_marciais.artes)||[];let n=0;for(const x of a)n+=(x.tecnicas||[]).length;console.log('artes',a.length,'tecnicas',n)"