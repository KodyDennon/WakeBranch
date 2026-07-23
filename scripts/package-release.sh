#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
BUILD_ROOT="${BUILD_ROOT:-$PROJECT_DIR/build}"
APP_DIR="$BUILD_ROOT/WakeBranch.app"
DIST_DIR="$BUILD_ROOT/dist"
VERSION="${VERSION:?Set VERSION to the release version, for example 1.0.0}"
DISK_IMAGE="$DIST_DIR/WakeBranch-$VERSION-macos-universal.dmg"
STAGING_DIR="$(mktemp -d "${TMPDIR:-/tmp}/wakebranch-dmg.XXXXXX")"

cleanup() {
    rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

if [[ ! -d "$APP_DIR" ]]; then
    echo "Build the app before packaging: ./scripts/build-app.sh" >&2
    exit 1
fi

rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

ditto "$APP_DIR" "$STAGING_DIR/WakeBranch.app"
ln -s /Applications "$STAGING_DIR/Applications"

hdiutil create \
    -volname "WakeBranch $VERSION" \
    -srcfolder "$STAGING_DIR" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$DISK_IMAGE"

hdiutil verify "$DISK_IMAGE"

(
    cd "$DIST_DIR"
    shasum -a 256 "${DISK_IMAGE:t}" > "${DISK_IMAGE:t}.sha256"
)

echo "$DISK_IMAGE"
