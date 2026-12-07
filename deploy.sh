#!/usr/bin/env bash
# Install the built core, trainer and native table into a larp package.
set -euo pipefail
LARP="${LARP:-$HOME/Downloads/larplinux/Larp}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

test -f "$HERE/dist/shvi_core.dll" || { echo "build first: make" >&2; exit 1; }
test -f "$HERE/dist/trainer.asi"   || { echo "build first: make" >&2; exit 1; }

mkdir -p "$LARP/mods/plugins" "$LARP/mods/natives"
cp "$HERE/dist/shvi_core.dll" "$LARP/mods/shvi_core.dll"
cp "$HERE/dist/trainer.asi"   "$LARP/mods/plugins/trainer.asi"
cp "$HERE/vendor/shvi/nativedb/db/1794606036/native_table_full.json" \
   "$LARP/mods/natives/1794606036.json"
echo "installed into $LARP/mods"
