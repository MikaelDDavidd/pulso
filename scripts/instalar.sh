#!/bin/sh
# Compila e instala em /Applications (a Gaveta precisa estar lá para o próprio ícone não sumir).
# Sem nada, instala os três; com nomes, só eles: scripts/instalar.sh Bau
set -e
cd "$(dirname "$0")/.."
scripts/build.sh
for NAME in ${*:-Pulso Gaveta Bau}; do
    TITLE="$NAME"
    [ "$NAME" = Bau ] && TITLE="Baú"
    osascript -e "tell application id \"dev.mikaeldavid.$(echo "$NAME" | tr '[:upper:]' '[:lower:]')\" to quit" 2>/dev/null || true
    while pgrep -x "$NAME" >/dev/null; do sleep 0.3; done
    rm -rf "/Applications/$TITLE.app"
    ditto "dist/$TITLE.app" "/Applications/$TITLE.app"
    open "/Applications/$TITLE.app"
done
