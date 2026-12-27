#!/bin/sh
# Compila e instala em /Applications.
set -e
cd "$(dirname "$0")/.."
scripts/build.sh
osascript -e 'tell application id "dev.mikaeldavid.pulso" to quit' 2>/dev/null || true
while pgrep -x Pulso >/dev/null; do sleep 0.3; done
rm -rf "/Applications/Pulso.app"
ditto "dist/Pulso.app" "/Applications/Pulso.app"
open "/Applications/Pulso.app"
