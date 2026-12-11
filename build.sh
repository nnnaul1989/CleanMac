#!/bin/sh
set -eu
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/outputs/MoleDesk.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$ROOT/outputs"
"$ROOT/Tools/build_app_icon.sh"
for ARCH in arm64 x86_64; do
  export CLANG_MODULE_CACHE_PATH="$ROOT/module-cache-$ARCH"
  export SWIFT_MODULE_CACHE_PATH="$ROOT/module-cache-$ARCH"
  mkdir -p "$CLANG_MODULE_CACHE_PATH"
  swift build -c release --disable-sandbox --manifest-cache local \
    --cache-path "$ROOT/swiftpm-cache" \
    --package-path "$ROOT" \
    --build-path "$ROOT/.build-$ARCH" \
    --triple "$ARCH-apple-macosx13.0"
done
lipo -create \
  "$ROOT/.build-arm64/release/MoleDesk" \
  "$ROOT/.build-x86_64/release/MoleDesk" \
  -output "$APP/Contents/MacOS/MoleDesk"
cp "$ROOT/Info.plist" "$APP/Contents/Info.plist"
if [ -f "$ROOT/Resources/AppIcon.icns" ]; then
  cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
  cp "$ROOT/Resources/AppIcon.png" "$APP/Contents/Resources/AppIcon.png"
fi
# The Swift linker signs the executable with its product name. Re-sign the
# assembled app using the bundle identifier so macOS sees one consistent app.
SIGNING_IDENTITY="${MOLEDESK_SIGNING_IDENTITY:--}"
if [ "$SIGNING_IDENTITY" = "-" ]; then
  /usr/bin/codesign --force --deep --sign - --identifier local.moledesk.app "$APP"
  echo "Signed with an ad-hoc signature (permissions may need approval again after rebuilding)."
else
  /usr/bin/codesign --force --deep --options runtime --timestamp \
    --sign "$SIGNING_IDENTITY" --identifier local.moledesk.app "$APP"
  echo "Signed with $SIGNING_IDENTITY"
fi
echo "Built $APP"
