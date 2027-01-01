#!/usr/bin/env bash
R="${GITHUB_WORKSPACE:-$(pwd)}"
cd "$R"
git --no-pager diff --stat | tail -25