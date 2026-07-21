#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
APP_DIR="${1:-$PROJECT_DIR/build/WakeBranch.app}"
NOTARY_KEY_PATH="${NOTARY_KEY_PATH:?Set NOTARY_KEY_PATH to the App Store Connect API key file}"
NOTARY_KEY_ID="${NOTARY_KEY_ID:?Set NOTARY_KEY_ID}"
NOTARY_ISSUER_ID="${NOTARY_ISSUER_ID:?Set NOTARY_ISSUER_ID}"
SUBMISSION_ARCHIVE="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/WakeBranch-notarization.zip"

if [[ ! -d "$APP_DIR" ]]; then
    echo "App not found: $APP_DIR" >&2
    exit 1
fi

ditto -c -k --keepParent "$APP_DIR" "$SUBMISSION_ARCHIVE"

xcrun notarytool submit "$SUBMISSION_ARCHIVE" \
    --key "$NOTARY_KEY_PATH" \
    --key-id "$NOTARY_KEY_ID" \
    --issuer "$NOTARY_ISSUER_ID" \
    --wait

xcrun stapler staple "$APP_DIR"
xcrun stapler validate "$APP_DIR"
spctl --assess --type execute --verbose=2 "$APP_DIR"
