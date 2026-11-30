#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Saves the changes made in engine/src back into the repository: one patch
# per modified upstream file in src/chromium/patches/, and every new file in
# src/chromium/overlay/. A modified file that is already in the overlay is
# copied back there instead. Files rewritten by brand.py are skipped.
#
# Changes inside Chromium's third_party submodules are not picked up.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

PATCHES_DIR="$ROOT_DIR/src/chromium/patches"
OVERLAY_DIR="$ROOT_DIR/src/chromium/overlay"

cd "$SRC_DIR"

deleted="$(git diff --name-only --diff-filter=D --ignore-submodules=all HEAD)"
if [ -n "$deleted" ]; then
  echo "Deleted upstream files cannot be exported; restore them and patch the build files instead:" >&2
  echo "$deleted" >&2
  exit 1
fi

branded="$(python3 "$ROOT_DIR/scripts/chromium/brand.py" "$SRC_DIR" --list)"

find "$PATCHES_DIR" -name '*.patch' -delete
find "$PATCHES_DIR" -mindepth 1 -type d -empty -delete

count=0
while IFS= read -r file; do
  if grep -qxF "$file" <<< "$branded"; then
    continue
  elif [ -e "$OVERLAY_DIR/$file" ]; then
    cp -p "$file" "$OVERLAY_DIR/$file"
  else
    mkdir -p "$PATCHES_DIR/$(dirname "$file")"
    git diff --binary HEAD -- "$file" > "$PATCHES_DIR/$file.patch"
    count=$((count + 1))
  fi
done < <(git diff --name-only --diff-filter=M --ignore-submodules=all HEAD)

while IFS= read -r file; do
  mkdir -p "$OVERLAY_DIR/$(dirname "$file")"
  cp -p "$file" "$OVERLAY_DIR/$file"
done < <(git ls-files --others --exclude-standard)

echo "Exported $count patches"
