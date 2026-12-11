#!/bin/sh
set -eu
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/outputs/MoleDesk.app"
OUTPUT="$ROOT/outputs/MoleDesk-1.0.dmg"
ZIP="$ROOT/outputs/MoleDesk-1.0.zip"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/moledesk-installer.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT INT TERM

"$ROOT/build.sh"
cp -R "$APP" "$STAGE/Mole Desk.app"
ln -s /Applications "$STAGE/Applications"
cp "$ROOT/Install.txt" "$STAGE/Cài đặt.txt"
mkdir -p "$STAGE/Mole Desk Installer"
cp -R "$APP" "$STAGE/Mole Desk Installer/Mole Desk.app"
cp "$ROOT/Install.txt" "$STAGE/Mole Desk Installer/Cài đặt.txt"
ditto -c -k --sequesterRsrc --keepParent "$STAGE/Mole Desk Installer" "$ZIP"
if hdiutil create -volname "Mole Desk" -srcfolder "$STAGE" -ov -format UDZO "$OUTPUT"; then
  echo "Created $OUTPUT"
else
  echo "DMG creation was unavailable here; the installable ZIP is at $ZIP"
fi
