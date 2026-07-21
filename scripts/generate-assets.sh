#!/bin/zsh
set -euo pipefail

PROJECT_DIR="${0:A:h:h}"
SOURCE_SVG="$PROJECT_DIR/Assets/AppIcon.svg"
ICONSET_DIR="$PROJECT_DIR/Assets/AppIcon.iconset"
MASTER_PNG="$PROJECT_DIR/Assets/AppIcon-1024.png"

if ! command -v magick >/dev/null 2>&1; then
    echo "ImageMagick is required to regenerate assets: brew install imagemagick" >&2
    exit 1
fi

mkdir -p "$ICONSET_DIR"
magick -background none "$SOURCE_SVG" -resize 1024x1024 "$MASTER_PNG"

for specification in \
    "16 icon_16x16.png" \
    "32 icon_16x16@2x.png" \
    "32 icon_32x32.png" \
    "64 icon_32x32@2x.png" \
    "128 icon_128x128.png" \
    "256 icon_128x128@2x.png" \
    "256 icon_256x256.png" \
    "512 icon_256x256@2x.png" \
    "512 icon_512x512.png" \
    "1024 icon_512x512@2x.png"
do
    dimensions="${specification%% *}"
    filename="${specification#* }"
    magick "$MASTER_PNG" -resize "${dimensions}x${dimensions}" "$ICONSET_DIR/$filename"
done

iconutil --convert icns --output "$PROJECT_DIR/Resources/WakeBranch.icns" "$ICONSET_DIR"
echo "Generated $PROJECT_DIR/Resources/WakeBranch.icns"
