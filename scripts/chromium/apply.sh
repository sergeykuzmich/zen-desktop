#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Applies Zen's changes to the Chromium checkout:
#   src/chromium/overlay/  files copied over engine/src (new files, binaries)
#   src/chromium/patches/  one patch per modified upstream file
#   brand.py               renames the product in the UI strings
#
# Changes are left uncommitted so the Chromium revision stays the build's
# reported revision. Refuses to touch a checkout with local modifications
# unless --reset is given, in which case those modifications are discarded.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

PATCHES_DIR="$ROOT_DIR/src/chromium/patches"
OVERLAY_DIR="$ROOT_DIR/src/chromium/overlay"

cd "$SRC_DIR"

if [ -n "$(git status --porcelain --untracked-files=no --ignore-submodules=all)" ]; then
  if [ "${1:-}" != "--reset" ]; then
    echo "engine/src has local modifications. Run 'npm run export' to save them," >&2
    echo "or 'npm run import -- --reset' to discard them." >&2
    exit 1
  fi
  git checkout --quiet -- .
fi

rsync -a --exclude .gitkeep "$OVERLAY_DIR/" "$SRC_DIR/"

count=0
while IFS= read -r patch; do
  git apply --whitespace=nowarn "$patch" || {
    echo "Failed to apply ${patch#"$ROOT_DIR/"}" >&2
    exit 1
  }
  count=$((count + 1))
done < <(find "$PATCHES_DIR" -name '*.patch' | sort)

python3 "$ROOT_DIR/scripts/chromium/brand.py" "$SRC_DIR"

echo "Applied $count patches to Chromium $CHROMIUM_VERSION"
