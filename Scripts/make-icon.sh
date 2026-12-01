#!/usr/bin/env bash
# Regenerates Resources/AppIcon.icns from the SwiftUI drawing in
# Sources/OrbitaUI/Brand/AppIconView.swift. Run it after changing the logo;
# the result is committed, so a normal build does not need this step.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

MASTER="$WORK/icon-1024.png"
ICONSET="$WORK/AppIcon.iconset"
mkdir -p "$ICONSET"

swift run --package-path "$ROOT" orbita-dev icon "$MASTER"

for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$MASTER" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$MASTER" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done

iconutil --convert icns "$ICONSET" --output "$ROOT/Resources/AppIcon.icns"
mkdir -p "$ROOT/docs"
sips -z 256 256 "$MASTER" --out "$ROOT/docs/icon.png" >/dev/null
echo "wrote Resources/AppIcon.icns and docs/icon.png"
