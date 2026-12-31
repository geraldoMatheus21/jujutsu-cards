#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
npm ci --no-audit --no-fund || npm install --no-audit --no-fund
npm run build
grep -n 'emAlcance' src/engine/acao.ts | head -5
