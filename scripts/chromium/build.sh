#!/usr/bin/env bash
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

# Generates the build directory from configs/chromium/*.gn and builds.
# ZEN_BUILD_CONFIG selects dev (default) or release.
# Extra arguments are passed to autoninja, e.g. `-j 4`.

set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

CONFIG="${ZEN_BUILD_CONFIG:-dev}"
CONFIG_DIR="$ROOT_DIR/configs/chromium"

cd "$SRC_DIR"
mkdir -p "$OUT_DIR"
cat "$CONFIG_DIR/common.gn" "$CONFIG_DIR/$CONFIG.gn" > "$OUT_DIR/args.gn"

gn gen "$OUT_DIR"
autoninja -C "$OUT_DIR" chrome "$@"
