#!/bin/bash
# Translate the web game's modules into src/client/Web/Games. Run `npm install` in this folder once first.
# Usage: tools/port/build.sh [web js folder]. The files it makes replace the ones with the same names.
set -e
cd "$(dirname "$0")"
node port.mjs "${1:-../../../js}" ../../src/client/Web/Games
for _ in 1 2 3; do "${STYLUA:-stylua}" --config-path ../../stylua.toml ../../src/client/Web/Games; done
