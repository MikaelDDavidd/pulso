#!/bin/sh
# Monta dist/Pulso.app e dist/Gaveta.app, assinados.
set -e
cd "$(dirname "$0")/.."
VERSION=0.1.0
IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | grep 'Apple Development' | grep -v REVOKED | head -1 | awk '{print $2}')}"
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
rm -rf dist
for NAME in Pulso Gaveta; do
    ID="dev.mikaeldavid.$(echo "$NAME" | tr '[:upper:]' '[:lower:]')"
    APP="dist/$NAME.app"
    mkdir -p "$APP/Contents/MacOS"
    cp "$BIN/$NAME" "$APP/Contents/MacOS/$NAME"
    strip -x "$APP/Contents/MacOS/$NAME"
    cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>$NAME</string>
<key>CFBundleIdentifier</key><string>$ID</string>
<key>CFBundleName</key><string>$NAME</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
    codesign --force --options runtime --sign "${IDENTITY:--}" "$APP"
done
du -sh dist/*.app
