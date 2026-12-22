#!/bin/bash
# Build OurTaiko.Runtime.dll (and, for split-assembly releases, OurTaiko.Core.dll)
# from a patched source tree using the matching app's shipped Unity assemblies.
#
#   build-runtime-dll.sh [source-tree] [app] [output-dir]
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
SRC=${1:-$HERE/../OurTaikoPlay}
APP=${2:-/Applications/OurTaikoPlay.app}
OUT=${3:-$HERE/build}
MANAGED="$APP/Contents/Resources/Data/Managed"
RUNTIME_SRC="$SRC/Assets/OurTaiko/Runtime"
CORE_ASMDEF="$RUNTIME_SRC/Core/OurTaiko.Core.asmdef"

[ -d "$RUNTIME_SRC" ] || { echo "no Assets/OurTaiko/Runtime in $SRC" >&2; exit 1; }
[ -d "$MANAGED" ] || { echo "no Managed assemblies in $APP" >&2; exit 1; }

CSC=$(find "${DOTNET_ROOT:-/opt/homebrew/Cellar/dotnet}" -path '*/Roslyn/bincore/csc.dll' 2>/dev/null | sort | tail -1)
if [ -z "$CSC" ]; then
  CSC=$(find /usr/local/share/dotnet /opt/homebrew/share/dotnet -path '*/Roslyn/bincore/csc.dll' 2>/dev/null | sort | tail -1)
fi
[ -n "$CSC" ] || { echo "csc.dll not found; install the .NET SDK" >&2; exit 1; }
mkdir -p "$OUT"

# Keep the old single-assembly build for releases before the project split.
SPLIT=0
[ -f "$CORE_ASMDEF" ] && SPLIT=1

# The result and dan boards paint their simplified/traditional labels into PNG resources.
ART="$OUT/art"
rm -rf "$ART"
mkdir -p "$ART"
[ -f "$RUNTIME_SRC/Scenes/ResultArt.cs" ] \
  && "$HERE/make-result-art.py" "$SRC" "$ART" >/dev/null
[ -f "$RUNTIME_SRC/Scenes/DanExamArt.cs" ] \
  && "$HERE/make-dan-exam-art.py" "$SRC" "$ART" >/dev/null
FONT="$HERE/../FOT-OedKtrStdE.otf"
RESOURCES=()
for art in difficulty judge score clear clear_dark; do
  for lang in zh zh_tw; do
    [ -f "$ART/$art.$lang.png" ] \
      && RESOURCES+=("-resource:$ART/$art.$lang.png,OurTaiko.Art.$art.$lang.png")
  done
done
if [ -f "$RUNTIME_SRC/Text/InGameFont.cs" ] || [ -f "$RUNTIME_SRC/Core/InGameFont.cs" ]; then
  [ -f "$FONT" ] || { echo "FOT-OedKtrStdE.otf is required; put it next to tools/" >&2; exit 1; }
  RESOURCES+=("-resource:$FONT,OurTaiko.Art.OedKtrStdE.otf")
  echo "font   $FONT"
fi
for art in "$ART"/exam_*.png "$ART"/confirm_*.png; do
  [ -f "$art" ] && RESOURCES+=("-resource:$art,OurTaiko.Art.$(basename "$art")")
done

COMMON_FLAGS=(-nologo -target:library -langversion:9 -nostdlib -optimize+ -debug- -unsafe \
  -define:UNITY_2023_3_OR_NEWER -define:UNITY_6000_0_OR_NEWER \
  -define:UNITY_STANDALONE -define:UNITY_STANDALONE_OSX -define:ENABLE_MONO)

write_references() {
  local rsp=$1
  {
    find "$MANAGED" -maxdepth 1 -name '*.dll' \
      ! -name 'OurTaiko.Runtime.dll' ! -name 'OurTaiko.Core.dll' | sort | sed 's/^/-r:/'
  } > "$rsp"
}

compile() {
  local assembly=$1 rsp=$2 log=$3 embed_resources=${4:-0}
  local command=(dotnet "$CSC" "${COMMON_FLAGS[@]}")
  if [ "$embed_resources" = 1 ]; then command+=("${RESOURCES[@]}"); fi
  command+=("-out:$OUT/OurTaiko.$assembly.dll" "@$rsp")
  rm -f "$OUT/OurTaiko.$assembly.dll"
  set +e
  "${command[@]}" > "$log" 2>&1
  local status=$?
  set -e
  grep -v 'warning CS' "$log" | grep -E 'error|warning CS8' || true
  if [ "$status" -ne 0 ] || [ ! -f "$OUT/OurTaiko.$assembly.dll" ]; then
    echo "$assembly build failed (csc exit $status); see $log" >&2
    exit 1
  fi
  shasum -a 256 "$OUT/OurTaiko.$assembly.dll"
}

if [ "$SPLIT" = 1 ]; then
  [ -f "$MANAGED/OurTaiko.Core.dll" ] || { echo "split source requires OurTaiko.Core.dll in $MANAGED" >&2; exit 1; }
  CORE_RSP="$OUT/core.rsp"
  write_references "$CORE_RSP"
  find "$RUNTIME_SRC/Core" -name '*.cs' | sort >> "$CORE_RSP"
  echo "== compile OurTaiko.Core.dll"
  compile Core "$CORE_RSP" "$OUT/core-compile.log" 0

  RUNTIME_RSP="$OUT/runtime.rsp"
  write_references "$RUNTIME_RSP"
  echo "-r:$OUT/OurTaiko.Core.dll" >> "$RUNTIME_RSP"
  find "$RUNTIME_SRC" -name '*.cs' ! -path "$RUNTIME_SRC/Core/*" | sort >> "$RUNTIME_RSP"
  echo "== compile OurTaiko.Runtime.dll against the rebuilt Core"
  compile Runtime "$RUNTIME_RSP" "$OUT/runtime-compile.log" 1
else
  RUNTIME_RSP="$OUT/runtime.rsp"
  {
    find "$MANAGED" -maxdepth 1 -name '*.dll' ! -name 'OurTaiko.Runtime.dll' | sort | sed 's/^/-r:/'
    find "$RUNTIME_SRC" -name '*.cs' | sort
  } > "$RUNTIME_RSP"
  echo "== compile OurTaiko.Runtime.dll"
  compile Runtime "$RUNTIME_RSP" "$OUT/runtime-compile.log" 1
  rm -f "$OUT/OurTaiko.Core.dll"
fi

echo "built $OUT/OurTaiko.Runtime.dll"
[ "$SPLIT" = 0 ] || echo "built $OUT/OurTaiko.Core.dll"
