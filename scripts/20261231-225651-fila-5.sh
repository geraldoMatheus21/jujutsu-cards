#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
grep -n 'validarTudo' src/App.tsx src/data/loader.ts | head -5