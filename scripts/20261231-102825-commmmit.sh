#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}" # x
cd "$R" # x
git checkout -- .github/workflows || true # x
git add -A # x
git -c user.name="geraldoMatheus21" -c user.email="196116525+geraldoMatheus21@users.noreply.github.com" commit -m "arena: ajustes" || echo "nada para commitar" # x
git pull --rebase --autostash origin main || true # x
git push # x
