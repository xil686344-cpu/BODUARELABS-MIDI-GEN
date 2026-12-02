#!/bin/bash
# Build .pkg installer - eseguire SU MAC con Xcode installato
# Uso: bash Build/crea-pkg.sh
set -e
cd "$(dirname "$0")/.."
APP_NAME="BoduareLabs MIDI-GEN"
BIN="MIDIGEN"
ID="com.boduarelabs.midigen"
VERSION="1.3.0"
BUILD_DIR=".build-pkg"
PAYLOAD="$BUILD_DIR/payload"

echo "1/6 build universale..."
swift build -c release --arch arm64 --arch x86_64

echo "2/6 creo icona .icns..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/icon.iconset"
# da JPG a PNG 1024 + set icone
sips -z 1024 1024 "Build/sfondo-dmg.jpg" --out "$BUILD_DIR/bg.png" >/dev/null 2>&1 || cp "Build/sfondo-dmg.jpg" "$BUILD_DIR/bg.png"
sips -z 1024 1024 "Build/icona.jpg" --out "$BUILD_DIR/icon-1024.png" >/dev/null
for S in 16 32 64 128 256 512; do
  D=$((S*2))
  sips -z $S $S "$BUILD_DIR/icon-1024.png" --out "$BUILD_DIR/icon.iconset/icon_${S}x${S}.png" >/dev/null
  sips -z $D $D "$BUILD_DIR/icon-1024.png" --out "$BUILD_DIR/icon.iconset/icon_${S}x${S}@2x.png" >/dev/null
done
cp "$BUILD_DIR/icon-1024.png" "$BUILD_DIR/icon.iconset/icon_512x512@2x.png"
iconutil -c icns "$BUILD_DIR/icon.iconset" -o "$BUILD_DIR/icona.icns"

echo "3/6 creo .app..."
mkdir -p "$PAYLOAD/$APP_NAME.app/Contents/MacOS"
mkdir -p "$PAYLOAD/$APP_NAME.app/Contents/Resources"
if [ -f ".build/apple/Products/Release/$BIN" ]; then BINPATH=".build/apple/Products/Release/$BIN"; else BINPATH=".build/release/$BIN"; fi
cp "$BINPATH" "$PAYLOAD/$APP_NAME.app/Contents/MacOS/$BIN"
cp Build/Info.plist "$PAYLOAD/$APP_NAME.app/Contents/Info.plist"
cp "$BUILD_DIR/icona.icns" "$PAYLOAD/$APP_NAME.app/Contents/Resources/icona.icns"
/usr/bin/plutil -insert CFBundleIconFile -string icona "$PAYLOAD/$APP_NAME.app/Contents/Info.plist" || /usr/bin/plutil -replace CFBundleIconFile -string icona "$PAYLOAD/$APP_NAME.app/Contents/Info.plist"
codesign --force --deep --sign - "$PAYLOAD/$APP_NAME.app"

echo "4/6 component pkg..."
pkgbuild --root "$PAYLOAD" --identifier "$ID" --version "$VERSION" --install-location "/Applications" --component-plist /dev/null "$BUILD_DIR/midigen-component.pkg" 2>/dev/null || pkgbuild --root "$PAYLOAD" --identifier "$ID" --version "$VERSION" --install-location "/Applications" "$BUILD_DIR/midigen-component.pkg"

echo "5/6 product pkg con sfondo..."
cp "$BUILD_DIR/bg.png" Build/pkg/background.png
productbuild --distribution Build/pkg/Distribution.xml --resources Build/pkg --package-path "$BUILD_DIR" "./$APP_NAME-$VERSION.pkg"

echo "6/6 fatto: $APP_NAME-$VERSION.pkg"
echo ""
echo "Per distribuzione a clienti (no avviso Gatekeeper):"
echo "  1. Firma Developer ID: productbuild --sign 'Developer ID Installer: TUO NOME (TEAMID)' ..."
echo "  2. Notarizza: xcrun notarytool submit *.pkg --wait --keychain-profile NOTARY"
echo "  3. Staple: xcrun stapler staple *.pkg"
