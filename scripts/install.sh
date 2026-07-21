#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
APP_SOURCE="$PROJECT_DIR/build/WakeBranch.app"
INSTALL_DIR="$HOME/Applications"
APP_DESTINATION="$INSTALL_DIR/WakeBranch.app"

"$PROJECT_DIR/scripts/build-app.sh"
mkdir -p "$INSTALL_DIR"

if [[ -d "$APP_DESTINATION" ]]; then
    osascript -e 'tell application "WakeBranch" to quit' 2>/dev/null || true
    ditto "$APP_SOURCE" "$APP_DESTINATION"
else
    ditto "$APP_SOURCE" "$APP_DESTINATION"
fi

open "$APP_DESTINATION"
echo "Installed and opened $APP_DESTINATION"
