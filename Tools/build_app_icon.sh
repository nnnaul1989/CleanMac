#!/bin/sh
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RESOURCES="$ROOT/Resources"
ICONSET="$RESOURCES/AppIcon.iconset"
mkdir -p "$ICONSET" "$ROOT/module-cache"
export CLANG_MODULE_CACHE_PATH="$ROOT/module-cache"
export SWIFT_MODULE_CACHE_PATH="$ROOT/module-cache"
swift "$ROOT/Tools/GenerateAppIcon.swift" "$RESOURCES/AppIcon.png"
sips -z 16 16 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_16x16.png" >/dev/null
sips -z 32 32 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_16x16@2x.png" >/dev/null
sips -z 32 32 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_32x32.png" >/dev/null
sips -z 64 64 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_32x32@2x.png" >/dev/null
sips -z 128 128 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_128x128.png" >/dev/null
sips -z 256 256 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_256x256.png" >/dev/null
sips -z 512 512 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_512x512.png" >/dev/null
sips -z 1024 1024 "$RESOURCES/AppIcon.png" --out "$ICONSET/icon_512x512@2x.png" >/dev/null
python3 - "$ICONSET" "$RESOURCES/AppIcon.icns" <<'PY'
import pathlib
import struct
import sys

iconset = pathlib.Path(sys.argv[1])
output = pathlib.Path(sys.argv[2])
images = [
    (b"icp4", "icon_16x16.png"),
    (b"icp5", "icon_32x32.png"),
    (b"icp6", "icon_32x32@2x.png"),
    (b"ic07", "icon_128x128.png"),
    (b"ic08", "icon_256x256.png"),
    (b"ic09", "icon_512x512.png"),
    (b"ic10", "icon_512x512@2x.png"),
]
chunks = []
for kind, filename in images:
    payload = (iconset / filename).read_bytes()
    chunks.append(struct.pack(">4sI", kind, len(payload) + 8) + payload)
body = b"".join(chunks)
output.write_bytes(struct.pack(">4sI", b"icns", len(body) + 8) + body)
PY
