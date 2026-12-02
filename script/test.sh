#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -z "${DEVELOPER_DIR:-}" ] && [ -x /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild ]; then export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer; fi
swift test -j 4 "$@"
