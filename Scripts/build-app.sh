#!/usr/bin/env bash
# Builds Orbita.app from source. Needs only Apple's Command Line Tools
# (xcode-select --install); Xcode is not required.
#
#   Scripts/build-app.sh             build into ./build/Orbita.app
#   Scripts/build-app.sh --install   also copy to /Applications and launch it
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="Orbita"
APP="$ROOT/build/$APP_NAME.app"
INSTALL=0

for argument in "$@"; do
  case "$argument" in
    --install) INSTALL=1 ;;
    *) echo "unknown option: $argument" >&2; exit 64 ;;
  esac
done

echo "==> Compiling (release)"
swift build --package-path "$ROOT" -c release --product "$APP_NAME"
BINARY="$(swift build --package-path "$ROOT" -c release --show-bin-path)/$APP_NAME"

echo "==> Assembling $APP_NAME.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BINARY" "$APP/Contents/MacOS/$APP_NAME"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
cp -R "$ROOT/Resources/"*.lproj "$APP/Contents/Resources/"

# Ad-hoc signature: enough to run on the Mac that built it, no Apple account.
echo "==> Signing (ad-hoc)"
codesign --force --sign - "$APP"

echo "==> Built $APP"

if [[ "$INSTALL" -eq 1 ]]; then
  DESTINATION="/Applications/$APP_NAME.app"
  echo "==> Installing to $DESTINATION"
  # Quit a running copy so the binary can be replaced.
  pkill -x "$APP_NAME" 2>/dev/null || true
  rm -rf "$DESTINATION"
  cp -R "$APP" "$DESTINATION"
  open "$DESTINATION"
  echo "==> Orbita is running. Look for the ring in the menu bar."
fi
