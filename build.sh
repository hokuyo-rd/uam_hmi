#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 HOKUYO AUTOMATIC CO., LTD.
# SPDX-License-Identifier: Apache-2.0
# Linux build without ROS (e.g. Ubuntu 22.04):
#   sudo apt install g++ cmake libprotobuf-dev protobuf-compiler \
#     libocct-data-exchange-dev libocct-ocaf-dev libocct-visualization-dev \
#     libocct-modeling-algorithms-dev libocct-modeling-data-dev libocct-foundation-dev
#   ./build.sh
# The web app is built with Flutter when it is installed; otherwise copy frontend/build/web from
# a machine that has it (the files are the same on every OS).
# For a ROS 2 workspace use colcon instead; see README.md.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"

if command -v flutter >/dev/null; then
  (cd "$root/frontend" && flutter build web --release --no-web-resources-cdn --no-tree-shake-icons)
elif [ ! -f "$root/frontend/build/web/index.html" ]; then
  echo "note: Flutter not found and frontend/build/web is missing; the server will run without the screen" >&2
fi

cmake -S "$root/server" -B "$root/server/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "$root/server/build" -j"$(nproc)"
(cd "$root/server/build" && ctest --output-on-failure)
echo "OK: $root/server/build/uam_hmi"
