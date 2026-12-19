#!/bin/sh
# Compila e instala em /Applications (a Gaveta precisa estar lá para o próprio ícone não sumir).
set -e
cd "$(dirname "$0")/.."
scripts/build.sh
for NAME in Pulso Gaveta; do
    osascript -e "tell application id \"dev.mikaeldavid.$(echo "$NAME" | tr '[:upper:]' '[:lower:]')\" to quit" 2>/dev/null || true
    while pgrep -x "$NAME" >/dev/null; do sleep 0.3; done
    rm -rf "/Applications/$NAME.app"
    ditto "dist/$NAME.app" "/Applications/$NAME.app"
    open "/Applications/$NAME.app"
done
