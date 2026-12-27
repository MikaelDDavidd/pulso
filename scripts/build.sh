#!/bin/sh
# Monta dist/Pulso.app, assinado.
set -e
cd "$(dirname "$0")/.."
# O actool roda num serviço que não segue a pasta atual: os caminhos dele vão absolutos.
# Para distribuir, a assinatura precisa do carimbo de hora (scripts/publicar.sh liga).
TIMESTAMP="${TIMESTAMP:-}"
VERSION="${VERSION:-0.1.0}"
IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | grep 'Apple Development' | grep -v REVOKED | head -1 | awk '{print $2}')}"
swift build -c release
BIN="$(swift build -c release --show-bin-path)"
rm -rf dist
APP="dist/Pulso.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
xcrun actool "$PWD/icons/Pulso.icon" --compile "$PWD/$APP/Contents/Resources" --app-icon Pulso \
    --platform macosx --minimum-deployment-target 26.0 --output-partial-info-plist "$BIN/Pulso-icone.plist" --errors >/dev/null
cp "$BIN/Pulso" "$APP/Contents/MacOS/Pulso"
strip -x "$APP/Contents/MacOS/Pulso"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Pulso</string>
<key>CFBundleIdentifier</key><string>dev.mikaeldavid.pulso</string>
<key>CFBundleName</key><string>Pulso</string>
<key>CFBundleIconName</key><string>Pulso</string>
<key>CFBundleIconFile</key><string>Pulso</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
# shellcheck disable=SC2086
codesign --force --options runtime $TIMESTAMP --sign "${IDENTITY:--}" "$APP"
du -sh "$APP"
