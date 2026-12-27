#!/bin/sh
# Gera dist/dmg/Pulso.dmg, assinado com Developer ID e notarizado.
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

# O app vai primeiro, para levar o próprio carimbo mesmo sem internet.
ditto -c -k --keepParent "dist/Pulso.app" dist/app.zip
notarize dist/app.zip
rm dist/app.zip
xcrun stapler staple -q "dist/Pulso.app"

mkdir -p dist/dmg
STAGE="$(mktemp -d)"
ditto "dist/Pulso.app" "$STAGE/Pulso.app"
ln -s /Applications "$STAGE/Applications"
DMG="dist/dmg/Pulso.dmg"
hdiutil create -quiet -volname "Pulso" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
rm -rf "$STAGE"
codesign --force --timestamp --sign "$IDENTITY" "$DMG"
notarize "$DMG"
xcrun stapler staple -q "$DMG"
spctl -a -t open --context context:primary-signature -v "$DMG"
ls -l "$DMG"
