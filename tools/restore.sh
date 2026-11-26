#!/bin/bash
# Restore the shipped Runtime and optional Core assemblies for the installed app.
#
#   restore.sh [--app APP] [--backup DIR] [--launch]
#   restore.sh <runtime-original.dll> [app] [backup-dir]   (legacy single assembly)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
APP=/Applications/OurTaikoPlay.app
BACKUP=$HERE/../backup
LAUNCH=0
RUNTIME_FILE=""
CORE_FILE=""
POSITIONAL=()
NAMED=0
while [ $# -gt 0 ]; do
  case "$1" in
    --core) CORE_FILE=$2; NAMED=1; shift 2 ;;
    --runtime) RUNTIME_FILE=$2; NAMED=1; shift 2 ;;
    --app) APP=$2; NAMED=1; shift 2 ;;
    --backup) BACKUP=$2; NAMED=1; shift 2 ;;
    --launch) LAUNCH=1; shift ;;
    -h|--help) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) POSITIONAL+=("$1"); shift ;;
  esac
done
if [ "$NAMED" = 0 ] && [ ${#POSITIONAL[@]} -gt 0 ]; then
  RUNTIME_FILE=${POSITIONAL[0]}
  [ ${#POSITIONAL[@]} -lt 2 ] || APP=${POSITIONAL[1]}
  [ ${#POSITIONAL[@]} -lt 3 ] || BACKUP=${POSITIONAL[2]}
fi
MANAGED="$APP/Contents/Resources/Data/Managed"
TARGET_RUNTIME="$MANAGED/OurTaiko.Runtime.dll"
TARGET_CORE="$MANAGED/OurTaiko.Core.dll"
VERSION=$(defaults read "$APP/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo "")
[ -f "$TARGET_RUNTIME" ] || { echo "no $TARGET_RUNTIME" >&2; exit 1; }
if [ -z "$RUNTIME_FILE" ]; then RUNTIME_FILE="$BACKUP/OurTaiko.Runtime.$VERSION.original.dll"; fi
if [ -f "$TARGET_CORE" ] && [ -z "$CORE_FILE" ]; then CORE_FILE="$BACKUP/OurTaiko.Core.$VERSION.original.dll"; fi
[ -f "$RUNTIME_FILE" ] || { echo "no Runtime backup at $RUNTIME_FILE" >&2; exit 1; }
if [ -f "$TARGET_CORE" ]; then [ -f "$CORE_FILE" ] || { echo "no Core backup at $CORE_FILE" >&2; exit 1; }; fi
STAMP=$(date +%Y%m%d-%H%M%S)

osascript -e 'quit app "OurTaikoPlay"' >/dev/null 2>&1 || true
sleep 2
if [ -f "$TARGET_CORE" ] && ! cmp -s "$CORE_FILE" "$TARGET_CORE"; then
  cp -p "$TARGET_CORE" "$BACKUP/OurTaiko.Core.pre-$STAMP.dll"
  cp "$CORE_FILE" "$TARGET_CORE"
  echo "restored Core from $CORE_FILE"
fi
if ! cmp -s "$RUNTIME_FILE" "$TARGET_RUNTIME"; then
  cp -p "$TARGET_RUNTIME" "$BACKUP/OurTaiko.Runtime.pre-$STAMP.dll"
  cp "$RUNTIME_FILE" "$TARGET_RUNTIME"
  echo "restored Runtime from $RUNTIME_FILE"
fi
shasum -a 256 "$TARGET_RUNTIME"
if [ -f "$TARGET_CORE" ]; then shasum -a 256 "$TARGET_CORE"; fi
if [ "$LAUNCH" = 1 ]; then open -a "$APP"; else echo "app stays closed (pass --launch to open it)"; fi
