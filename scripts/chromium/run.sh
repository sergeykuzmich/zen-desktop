#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Runs the built browser with a throwaway profile kept under engine/, so a
# development build never touches a real profile or the login keychain.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

name="$(sed -n 's/^PRODUCT_FULLNAME=//p' "$SRC_DIR/chrome/app/theme/chromium/BRANDING")"
binary="$SRC_DIR/$OUT_DIR/$name.app/Contents/MacOS/$name"
if [ ! -x "$binary" ]; then
  echo "engine/src/$OUT_DIR/$name.app is not built. Run 'npm run build' first." >&2
  exit 1
fi

# Crash dumps ignore --user-data-dir and would land in the real profile location.
export BREAKPAD_DUMP_LOCATION="$ENGINE_DIR/dev-profile/Crashpad"

exec "$binary" --user-data-dir="$ENGINE_DIR/dev-profile" --use-mock-keychain "$@"
