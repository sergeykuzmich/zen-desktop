#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Regenerates the icon files in src/chromium/overlay from configs/branding.
# The results are committed, so this only needs to run when the artwork
# changes. Needs Xcode (actool) and a fetched engine/src.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

ART="$ROOT_DIR/configs/branding/release"
OVERLAY="$ROOT_DIR/src/chromium/overlay"
THEME="chrome/app/theme"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

resize() { sips -z "$2" "$2" "$1" --out "$3" > /dev/null; }
place() { mkdir -p "$(dirname "$OVERLAY/$2")" && cp "$1" "$OVERLAY/$2"; }

# App icon. Chromium's asset catalog layout is reused with Zen's artwork;
# logo-mac.png already has the margins macOS expects.
catalog="$tmp/Assets.xcassets"
cp -R "$SRC_DIR/$THEME/chromium/mac/Assets.xcassets" "$catalog"
for size in 16 32 64 128 256 512 1024; do
  resize "$ART/logo-mac.png" "$size" "$catalog/AppIcon.appiconset/appicon_$size.png"
done
resize "$ART/logo-mac.png" 256 "$catalog/Icon.iconset/icon_256x256.png"
resize "$ART/logo-mac.png" 512 "$catalog/Icon.iconset/icon_256x256@2x.png"

mkdir "$tmp/out"
xcrun actool --compile "$tmp/out" --platform macosx --target-device mac \
  --minimum-deployment-target 13.0 --app-icon AppIcon \
  --output-partial-info-plist "$tmp/partial.plist" \
  --errors --warnings "$catalog" > "$tmp/actool.log" || { cat "$tmp/actool.log" >&2; exit 1; }
place "$tmp/out/Assets.car" "$THEME/chromium/mac/Assets.car"
place "$tmp/out/AppIcon.icns" "$THEME/chromium/mac/app.icns"

# In-app product logos.
for size in 16 24 48 64 128 256; do
  place "$ART/logo$size.png" "$THEME/chromium/product_logo_$size.png"
done
place "$ART/content/about-logo.svg" "$THEME/chromium/product_logo.svg"
place "$ART/content/about-logo.svg" "$THEME/chromium/product_logo_animation.svg"

resize "$ART/logo64.png" 44 "$tmp/logo44.png"
for scale in 100:16:32:22 200:32:64:44; do
  IFS=: read -r percent small large wordmark <<< "$scale"
  [ "$wordmark" = 44 ] && wordmark_file="$tmp/logo44.png" || wordmark_file="$ART/logo22.png"
  place "$ART/logo$small.png" "$THEME/default_${percent}_percent/chromium/product_logo_16.png"
  place "$ART/logo$large.png" "$THEME/default_${percent}_percent/chromium/product_logo_32.png"
  # Zen has no raster wordmark, so the places that show one get the logo.
  place "$wordmark_file" "$THEME/default_${percent}_percent/chromium/product_logo_name_22.png"
  place "$wordmark_file" "$THEME/default_${percent}_percent/chromium/product_logo_name_22_white.png"
  place "$ART/logo$small.png" "components/resources/default_${percent}_percent/chromium/favicon_product.png"
  place "$ART/logo$large.png" "components/resources/default_${percent}_percent/chromium/product_logo.png"
  place "$ART/logo$large.png" "components/resources/default_${percent}_percent/chromium/product_logo_white.png"
done

echo "Regenerated icons in ${OVERLAY#"$ROOT_DIR/"}"
