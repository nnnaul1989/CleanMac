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
echo "Built $APP"
