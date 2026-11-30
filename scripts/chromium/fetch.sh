#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Fetches depot_tools and a history-less Chromium checkout at the version
# pinned in chromium.json into engine/.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

mkdir -p "$ENGINE_DIR"

if [ ! -d "$DEPOT_TOOLS_DIR" ]; then
  git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS_DIR"
fi

# DEPOT_TOOLS_UPDATE=0 keeps depot_tools from updating itself, which also
# skips its tool bootstrap, so that has to be done explicitly.
"$DEPOT_TOOLS_DIR/ensure_bootstrap"

cat > "$ENGINE_DIR/.gclient" <<EOF
solutions = [
  {
    "name": "src",
    "url": "https://chromium.googlesource.com/chromium/src.git@$CHROMIUM_VERSION",
    "managed": False,
    "custom_deps": {},
    "custom_vars": {},
  },
]
target_os = ["mac"]
EOF

cd "$ENGINE_DIR"
gclient sync --nohooks --no-history --delete_unversioned_trees "$@"
gclient runhooks
