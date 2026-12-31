#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
npx vitest run tests/hexGrid.test.ts 2>&1 | tail -15