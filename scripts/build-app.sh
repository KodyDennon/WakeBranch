#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
BUILD_ROOT="${BUILD_ROOT:-$PROJECT_DIR/build}"
APP_DIR="$BUILD_ROOT/WakeBranch.app"
CONTENTS_DIR="$APP_DIR/Contents"
SIGNING_IDENTITY="${SIGNING_IDENTITY:--}"

if [[ -n "${VERSION:-}" ]]; then
    APP_VERSION="$VERSION"
else
    latest_tag="$(git -C "$PROJECT_DIR" describe --tags --match 'v[0-9]*' --abbrev=0 2>/dev/null || true)"
    APP_VERSION="${latest_tag#v}"
    APP_VERSION="${APP_VERSION:-0.1.0-dev}"
fi

BUILD_NUMBER="${BUILD_NUMBER:-$(git -C "$PROJECT_DIR" rev-list --count HEAD)}"

swift build \
    --package-path "$PROJECT_DIR" \
    --configuration release \
    --arch arm64 \
    --arch x86_64 \
    --product WakeBranch \
    -Xswiftc -warnings-as-errors

BIN_DIR="$(
    swift build \
        --package-path "$PROJECT_DIR" \
        --configuration release \
        --arch arm64 \
        --arch x86_64 \
        --show-bin-path
)"

rm -rf "$APP_DIR"
mkdir -p "$CONTENTS_DIR/MacOS" "$CONTENTS_DIR/Resources"

ditto "$BIN_DIR/WakeBranch" "$CONTENTS_DIR/MacOS/WakeBranch"
ditto "$PROJECT_DIR/Resources/WakeBranch.icns" "$CONTENTS_DIR/Resources/WakeBranch.icns"
ditto "$PROJECT_DIR/Resources/PrivacyInfo.xcprivacy" "$CONTENTS_DIR/Resources/PrivacyInfo.xcprivacy"
ditto "$PROJECT_DIR/Resources/Info.plist" "$CONTENTS_DIR/Info.plist"

plutil -replace CFBundleShortVersionString -string "$APP_VERSION" "$CONTENTS_DIR/Info.plist"
plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$CONTENTS_DIR/Info.plist"

if [[ "$SIGNING_IDENTITY" == "-" ]]; then
    codesign --force --sign - "$APP_DIR"
else
    codesign \
        --force \
        --options runtime \
        --timestamp \
        --sign "$SIGNING_IDENTITY" \
        "$APP_DIR"
fi

codesign --verify --deep --strict --verbose=2 "$APP_DIR"
lipo "$CONTENTS_DIR/MacOS/WakeBranch" -verify_arch arm64 x86_64

echo "$APP_DIR"
