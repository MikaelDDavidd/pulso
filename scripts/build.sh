#!/bin/sh
# Monta dist/Pulso.app, dist/Gaveta.app e dist/Baú.app, assinados.
set -e
cd "$(dirname "$0")/.."
# Para distribuir, a assinatura precisa do carimbo de hora (scripts/publicar.sh liga).
TIMESTAMP="${TIMESTAMP:-}"
VERSION="${VERSION:-0.1.0}"
IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | grep 'Apple Development' | grep -v REVOKED | head -1 | awk '{print $2}')}"
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
rm -rf dist
for NAME in Pulso Gaveta Bau; do
    ID="dev.mikaeldavid.$(echo "$NAME" | tr '[:upper:]' '[:lower:]')"
    TITLE="$NAME"
    EXTRA=""
    RIGHTS=""
    if [ "$NAME" = Bau ]; then
        TITLE="Baú"
        EXTRA="$(cat scripts/bau-info.plist)"
        RIGHTS="--entitlements scripts/bau.entitlements"
    fi
    APP="dist/$TITLE.app"
    mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
    xcrun actool "icons/$NAME.icon" --compile "$APP/Contents/Resources" --app-icon "$NAME" \
        --platform macosx --minimum-deployment-target 26.0 --output-partial-info-plist "$BIN/$NAME-icone.plist" --errors >/dev/null
    cp "$BIN/$NAME" "$APP/Contents/MacOS/$NAME"
    strip -x "$APP/Contents/MacOS/$NAME"
    cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>$NAME</string>
<key>CFBundleIdentifier</key><string>$ID</string>
<key>CFBundleName</key><string>$TITLE</string>
<key>CFBundleIconName</key><string>$NAME</string>
<key>CFBundleIconFile</key><string>$NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
$EXTRA
</dict></plist>
PLIST
    # shellcheck disable=SC2086
    codesign --force --options runtime $TIMESTAMP $RIGHTS --sign "${IDENTITY:--}" "$APP"
done
du -sh dist/*.app
