#!/usr/bin/env bash
# Builds the single-file Windows exe into windows/build (works from macOS and Linux too).
set -euo pipefail
cd "$(dirname "$0")"
dotnet publish ../src/UnbloatMyPhone -c Release -r win-x64 -o build
echo "Built windows/build/UnbloatMyPhone.exe"
