#!/bin/sh
# Gera um .dmg por app, assinado com Developer ID e notarizado, em dist/dmg/.
# Uso: scripts/publicar.sh 0.1.0
set -e
cd "$(dirname "$0")/.."
VERSION="${1:?uso: scripts/publicar.sh <versão>}"
PROFILE="${NOTARY_PROFILE:-Hatchling}"
IDENTITY="$(security find-identity -v -p codesigning | grep 'Developer ID Application' | head -1 | awk '{print $2}')"
[ -n "$IDENTITY" ] || { echo "Sem certificado Developer ID Application no chaveiro." >&2; exit 1; }

notarize() {
    xcrun notarytool submit "$1" --keychain-profile "$PROFILE" --wait | tee /dev/stderr | grep -q "status: Accepted"
}

VERSION="$VERSION" SIGN_IDENTITY="$IDENTITY" TIMESTAMP=--timestamp scripts/build.sh

# Os apps vão primeiro, juntos, para cada um levar o próprio carimbo mesmo sem internet.
ditto -c -k --keepParent dist dist.zip
notarize dist.zip
rm dist.zip
for APP in dist/*.app; do xcrun stapler staple -q "$APP"; done

mkdir -p dist/dmg
for NAME in Pulso Gaveta Bau; do
    TITLE="$NAME"
    [ "$NAME" = Bau ] && TITLE="Baú"
    STAGE="$(mktemp -d)"
    ditto "dist/$TITLE.app" "$STAGE/$TITLE.app"
    ln -s /Applications "$STAGE/Applications"
    DMG="dist/dmg/$NAME.dmg"
    hdiutil create -quiet -volname "$TITLE" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
    rm -rf "$STAGE"
    codesign --force --timestamp --sign "$IDENTITY" "$DMG"
    notarize "$DMG"
    xcrun stapler staple -q "$DMG"
    spctl -a -t open --context context:primary-signature -v "$DMG"
done
ls -lh dist/dmg
