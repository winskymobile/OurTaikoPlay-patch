#!/bin/bash
# Install built assemblies into OurTaikoPlay.app, back up replaced files, check
# serialized layouts, and merge newly added settings without losing player values.
#
#   install.sh [--core FILE] [--runtime FILE] [--app APP] [--backup DIR] [--launch]
#   install.sh <runtime.dll> [app] [backup-dir]       (single-assembly releases)
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
CORE=""
RUNTIME=""
APP=/Applications/OurTaikoPlay.app
BACKUP=$HERE/../backup
LAUNCH=0
POSITIONAL=()
NAMED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --core) CORE=$2; NAMED=1; shift 2 ;;
    --runtime) RUNTIME=$2; NAMED=1; shift 2 ;;
    --app) APP=$2; NAMED=1; shift 2 ;;
    --backup) BACKUP=$2; NAMED=1; shift 2 ;;
    --launch) LAUNCH=1; shift ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) POSITIONAL+=("$1"); shift ;;
  esac
done
if [ "$NAMED" = 0 ]; then
  case ${#POSITIONAL[@]} in
    0) RUNTIME=$HERE/build/OurTaiko.Runtime.dll; [ -f "$HERE/build/OurTaiko.Core.dll" ] && CORE=$HERE/build/OurTaiko.Core.dll ;;
    1) RUNTIME=${POSITIONAL[0]} ;;
    2) RUNTIME=${POSITIONAL[0]}; APP=${POSITIONAL[1]} ;;
    3) RUNTIME=${POSITIONAL[0]}; APP=${POSITIONAL[1]}; BACKUP=${POSITIONAL[2]} ;;
    *) echo "too many arguments" >&2; exit 2 ;;
  esac
fi
[ -n "$RUNTIME" ] || RUNTIME=$HERE/build/OurTaiko.Runtime.dll
MANAGED="$APP/Contents/Resources/Data/Managed"
TARGET_RUNTIME="$MANAGED/OurTaiko.Runtime.dll"
TARGET_CORE="$MANAGED/OurTaiko.Core.dll"
DATA="$HOME/Library/Application Support/OurTaiko/OurTaikoPlay"
STAMP=$(date +%Y%m%d-%H%M%S)

[ -f "$RUNTIME" ] || { echo "no built runtime dll at $RUNTIME" >&2; exit 1; }
[ -f "$TARGET_RUNTIME" ] || { echo "no $TARGET_RUNTIME" >&2; exit 1; }
if [ -f "$TARGET_CORE" ] && [ -z "$CORE" ]; then
  echo "this app uses split assemblies; pass --core <OurTaiko.Core.dll> as well" >&2
  exit 1
fi
if [ -n "$CORE" ]; then
  [ -f "$CORE" ] || { echo "no built core dll at $CORE" >&2; exit 1; }
  [ -f "$TARGET_CORE" ] || { echo "no $TARGET_CORE" >&2; exit 1; }
fi
mkdir -p "$BACKUP"
VERSION=$(defaults read "$APP/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "")
ORIGINAL_RUNTIME="$BACKUP/OurTaiko.Runtime.$VERSION.original.dll"
ORIGINAL_CORE="$BACKUP/OurTaiko.Core.$VERSION.original.dll"
if [ -f "$ORIGINAL_RUNTIME" ] && [ "${SKIP_LAYOUT_CHECK:-0}" != "1" ]; then
  echo "checking Runtime serialized layout against $(basename "$ORIGINAL_RUNTIME")"
  "$HERE/check-layout.sh" "$ORIGINAL_RUNTIME" "$RUNTIME"
fi
if [ -n "$CORE" ] && [ -f "$ORIGINAL_CORE" ] && [ "${SKIP_LAYOUT_CHECK:-0}" != "1" ]; then
  echo "checking Core serialized layout against $(basename "$ORIGINAL_CORE")"
  "$HERE/check-layout.sh" "$ORIGINAL_CORE" "$CORE"
fi

# Stage both replacements before touching either assembly, then keep a timestamped
# rollback copy for every target that changes.
RUNTIME_TMP="$MANAGED/.OurTaiko.Runtime.$STAMP.tmp"
CORE_TMP="$MANAGED/.OurTaiko.Core.$STAMP.tmp"
cp "$RUNTIME" "$RUNTIME_TMP"
if [ -n "$CORE" ]; then cp "$CORE" "$CORE_TMP"; fi
# Sending an Apple event to a stopped app can launch it just to deliver the event.
# Only ask an existing game process to quit; --launch remains the sole launch path.
if pgrep -f "$APP/Contents/MacOS/" >/dev/null 2>&1; then
  osascript -e 'quit app "OurTaikoPlay"' >/dev/null 2>&1 || true
  sleep 2
fi
RUNTIME_PRE="$BACKUP/OurTaiko.Runtime.pre-$STAMP.dll"
CORE_PRE="$BACKUP/OurTaiko.Core.pre-$STAMP.dll"
CORE_CHANGED=0
RUNTIME_CHANGED=0
rollback() {
  status=$?
  if [ "$status" -ne 0 ]; then
    [ "$CORE_CHANGED" = 0 ] || cp -p "$CORE_PRE" "$TARGET_CORE"
    [ "$RUNTIME_CHANGED" = 0 ] || cp -p "$RUNTIME_PRE" "$TARGET_RUNTIME"
  fi
  rm -f "$RUNTIME_TMP" "$CORE_TMP"
  exit "$status"
}
trap rollback EXIT
if [ -n "$CORE" ] && ! cmp -s "$CORE" "$TARGET_CORE"; then
  cp -p "$TARGET_CORE" "$CORE_PRE"
  mv -f "$CORE_TMP" "$TARGET_CORE"
  CORE_CHANGED=1
  echo "installed Core    -> $TARGET_CORE"
fi
if ! cmp -s "$RUNTIME" "$TARGET_RUNTIME"; then
  cp -p "$TARGET_RUNTIME" "$RUNTIME_PRE"
  mv -f "$RUNTIME_TMP" "$TARGET_RUNTIME"
  RUNTIME_CHANGED=1
  echo "installed Runtime -> $TARGET_RUNTIME"
fi
trap - EXIT
rm -f "$RUNTIME_TMP" "$CORE_TMP"
[ "$CORE_CHANGED" = 0 ] || echo "backed up old Core    -> $CORE_PRE"
[ "$RUNTIME_CHANGED" = 0 ] || echo "backed up old Runtime -> $RUNTIME_PRE"
[ "$CORE" = "" ] || shasum -a 256 "$TARGET_CORE"
shasum -a 256 "$TARGET_RUNTIME"

# The patched game keeps player data in Application Support. Add bundle defaults
# that are missing from the player's settings file, preserving all current values.
if [ -f "$DATA/settings.json" ]; then
  python3 - "$APP/settings.json" "$DATA/settings.json" "$STAMP" <<'PY'
import json, os, shutil, sys
bundle, data, stamp = sys.argv[1:4]
def merge(old, new):
    if isinstance(old, dict) and isinstance(new, dict):
        out = dict(old)
        for k, v in new.items():
            if k not in old:
                out[k] = v
            elif isinstance(old[k], type(v)) or (old[k] is None and v is None):
                out[k] = merge(old[k], v)
        return out
    return old if old is not None else new
src = json.load(open(bundle)) if os.path.exists(bundle) else {}
old = json.load(open(data))
shutil.copy2(data, f"{data}.bak-{stamp}")
json.dump(merge(old, src), open(data, "w"), ensure_ascii=False, indent=2)
print("merged settings ->", data)
print("backup          ->", f"{data}.bak-{stamp}")
PY
fi

if [ "$LAUNCH" = "1" ]; then open -a "$APP"; echo "launched $APP"; else echo "app stays closed (pass --launch to open it)"; fi
echo "done"
