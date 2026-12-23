#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --path game --import
godot --headless --path game --export-release "Windows Desktop" ../build/SIMS5.exe
test -s build/SIMS5.pck
test -s build/SIMS5.exe
makensis -V2 installer/interno.nsi
test -s build/SIMS5_Setup.exe
