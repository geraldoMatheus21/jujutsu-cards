#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
grep -rn "$(printf '\r')" data src 2>/dev/null | head -5 || echo "OK: sem CR em data/src"