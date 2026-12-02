#!/bin/bash
# Crea .app + .dmg da terminale su Mac - BoduareLabs MIDI-GEN
# Uso: bash Build/crea-dmg.sh
set -e
APP_NAME="BoduareLabs MIDI-GEN"
BIN="MIDIGEN"
VERSION="1.2.0"
BUILD_DIR=".build-dmg"

echo "1/4 build release universale..."
swift build -c release --arch arm64 --arch x86_64

echo "2/4 creo $APP_NAME.app..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/$APP_NAME.app/Contents/MacOS"
mkdir -p "$BUILD_DIR/$APP_NAME.app/Contents/Resources"
cp .build/apple/Products/Release/$BIN "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/$BIN" 2>/dev/null || cp .build/release/$BIN "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/$BIN"
cp Build/Info.plist "$BUILD_DIR/$APP_NAME.app/Contents/Info.plist"
# icona opzionale: metti icona.icns in Build/ e scommenta:
# cp Build/icona.icns "$BUILD_DIR/$APP_NAME.app/Contents/Resources/"
# /usr/bin/plutil -insert CFBundleIconFile -string icona "$BUILD_DIR/$APP_NAME.app/Contents/Info.plist" || true

echo "3/4 firma ad-hoc (senza account Developer)..."
codesign --force --deep --sign - "$BUILD_DIR/$APP_NAME.app"

echo "4/4 creo DMG..."
rm -f "$APP_NAME-$VERSION.dmg"
hdiutil create -volname "$APP_NAME" -srcfolder "$BUILD_DIR/$APP_NAME.app" -ov -format UDZO "$APP_NAME-$VERSION.dmg"
echo "Fatto: $APP_NAME-$VERSION.dmg"
echo "NOTA: senza notarizzazione Apple, al primo avvio fare Click destro > Apri > Apri."
