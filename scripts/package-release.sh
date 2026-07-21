#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
BUILD_ROOT="${BUILD_ROOT:-$PROJECT_DIR/build}"
APP_DIR="$BUILD_ROOT/WakeBranch.app"
DIST_DIR="$BUILD_ROOT/dist"
VERSION="${VERSION:?Set VERSION to the release version, for example 1.0.0}"
ARCHIVE="$DIST_DIR/WakeBranch-$VERSION-macos-universal.zip"

if [[ ! -d "$APP_DIR" ]]; then
    echo "Build the app before packaging: ./scripts/build-app.sh" >&2
    exit 1
fi

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

ditto -c -k --keepParent "$APP_DIR" "$ARCHIVE"
(
    cd "$DIST_DIR"
    shasum -a 256 "${ARCHIVE:t}" > "${ARCHIVE:t}.sha256"
)

echo "$ARCHIVE"
