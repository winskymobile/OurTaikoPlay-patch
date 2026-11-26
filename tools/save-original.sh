#!/bin/bash
# Save each shipped OurTaiko assembly before patching. Run after an app update.
#
#   save-original.sh [app] [backup-dir]
#
# Existing originals are never overwritten. A differing installed DLL is kept as a
# timestamped .pre snapshot so the first unpatched copy remains intact.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
APP=${1:-/Applications/OurTaikoPlay.app}
BACKUP=${2:-$HERE/../backup}
MANAGED="$APP/Contents/Resources/Data/Managed"
STAMP=$(date +%Y%m%d-%H%M%S)
VERSION=$(defaults read "$APP/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo unknown)

[ -d "$MANAGED" ] || { echo "no Managed assemblies in $APP" >&2; exit 1; }
[ -f "$MANAGED/OurTaiko.Runtime.dll" ] || { echo "no $MANAGED/OurTaiko.Runtime.dll" >&2; exit 1; }
mkdir -p "$BACKUP"

save_one() {
  local name=$1 src="$MANAGED/OurTaiko.$1.dll" dest="$BACKUP/OurTaiko.$1.$VERSION.original.dll" have keep
  [ -f "$src" ] || return 0
  have=$(shasum -a 256 "$src" | cut -d' ' -f1)
  if [ -f "$dest" ]; then
    if [ "$have" = "$(shasum -a 256 "$dest" | cut -d' ' -f1)" ]; then
      echo "already saved -> $dest"
      shasum -a 256 "$dest"
      return 0
    fi
    keep="$BACKUP/OurTaiko.$name.$VERSION.pre-$STAMP.dll"
    cp -p "$src" "$keep"
    echo "kept differing copy -> $keep"
    echo "existing original untouched -> $dest"
    shasum -a 256 "$dest"
    return 0
  fi
  cp -p "$src" "$dest"
  echo "saved original -> $dest"
  shasum -a 256 "$dest"
}

save_one Core
save_one Runtime
