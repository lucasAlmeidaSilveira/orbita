#!/usr/bin/env bash
# Runs the unit tests. With full Xcode a plain `swift test` works; with only
# the Command Line Tools, Swift Testing has to be located by hand.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVELOPER_DIR_PATH="$(xcode-select -p)"

if [[ "$DEVELOPER_DIR_PATH" == *CommandLineTools* ]]; then
  FRAMEWORKS="$DEVELOPER_DIR_PATH/Library/Developer/Frameworks"
  exec swift test --package-path "$ROOT" \
    -Xswiftc -F -Xswiftc "$FRAMEWORKS" \
    -Xswiftc -plugin-path -Xswiftc "$DEVELOPER_DIR_PATH/usr/lib/swift/host/plugins/testing" \
    -Xlinker -F -Xlinker "$FRAMEWORKS" \
    -Xlinker -rpath -Xlinker "$FRAMEWORKS" \
    -Xlinker -rpath -Xlinker "$DEVELOPER_DIR_PATH/Library/Developer/usr/lib" \
    "$@"
fi

exec swift test --package-path "$ROOT" "$@"
