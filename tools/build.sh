#!/bin/bash
# Makes the download that players and AMP get, from the last commit. The version comes from server.mjs.
set -e
cd "$(dirname "$0")/.."
V=$(sed -n "s/^const VERSION = '\(.*\)';$/\1/p" server.mjs)
[ -n "$V" ] || { echo "No version in server.mjs"; exit 1; }
mkdir -p "builds/$V" builds/latest
git archive --format=zip -9 -o "builds/$V/EverythingAlpha-$V.zip" HEAD index.html js docs README.md CHANGELOG.md server.mjs start-server.bat
cp "builds/$V/EverythingAlpha-$V.zip" builds/latest/EverythingAlpha.zip
echo "Built $V: $(sha256sum < builds/latest/EverythingAlpha.zip | cut -d' ' -f1)"
