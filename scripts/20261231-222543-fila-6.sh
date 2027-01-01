#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
npm ci --no-audit --no-fund || npm install --no-audit --no-fund
npx vitest run tests/hexGrid.test.ts 2>&1 | tail -12