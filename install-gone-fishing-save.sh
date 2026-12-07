#!/usr/bin/env bash
# Install the shared Gone Fishing manual save into the active larp profile.
# Back up the profile first; this only adds the SARC0000 manual slot.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="${LARP_DATA:-$HOME/.local/share/larp}"
SLOT="SARC0000~f3a9b4e1a0576c96"

PROFILE="$(find "$DATA/data/7952987A/saves" -mindepth 2 -maxdepth 2 -type d 2>/dev/null | head -1 || true)"
if [ -z "$PROFILE" ]; then
  echo "No larp profile found under $DATA/data/7952987A/saves" >&2
  exit 1
fi
if [ -e "$PROFILE/$SLOT" ]; then
  echo "Already installed: $PROFILE/$SLOT"
  exit 0
fi
cp -a "$HERE/assets/gonefishing/$SLOT" "$PROFILE/"
echo "Installed $SLOT into $PROFILE"
echo "In game: Escape -> Game -> Load Game -> Gone Fishing"
