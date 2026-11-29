#!/bin/bash
# Write patches/<version>/declaration.txt: everything a later session (or a person) needs to
# understand and re-apply this patch set without reading the code again.
#
#   tools/make-declaration.sh [version]
#
# The file is one fact per line, '|' separated, '#' for comments:
#   app|version                 the app the set is cut for
#   base|commit                 the upstream commit the first module applies to
#   feature|n|name|title|ids    the coarse groups tools/patch-app.sh --feature takes
#   preset|name|ids             the named module lists
#   module|id|file|requires|files|sha256|paths
#   script|path|what it does|how to run it|sha256
#   artifact|path|what it is|sha256
#   entry|what|command
#
# Regenerate after changing a module, a preset or a script.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)

VERSION=${1:-}
if [ -z "$VERSION" ]; then
  VERSION=$(defaults read /Applications/OurTaikoPlay.app/Contents/Info.plist CFBundleShortVersionString 2>/dev/null || true)
fi
[ -n "$VERSION" ] || { echo "usage: tools/make-declaration.sh <version>" >&2; exit 1; }

PATCHSET=$ROOT/patches/$VERSION
MANIFEST=$PATCHSET/manifest.txt
[ -f "$MANIFEST" ] || { echo "no manifest at $MANIFEST" >&2; exit 1; }

BASE=$(awk -F'|' '$1=="base"{print $2; exit}' "$MANIFEST")
[ -n "$BASE" ] || { echo "no base| line in $MANIFEST" >&2; exit 1; }

OUT=$PATCHSET/declaration.txt
hash() { shasum -a 256 "$1" | cut -d' ' -f1; }

{
  echo "# OurTaikoPlay patch declaration for $VERSION"
  echo "# Regenerate with tools/make-declaration.sh; do not edit by hand."
  echo "# module: id | patch file | requires | changed files | sha256 of the patch | the paths"
  echo "app|$VERSION"
  echo "patchset|patches/$VERSION"
  echo "base|$BASE"
  echo "generated|$(date '+%Y-%m-%d %H:%M')"

  while IFS='|' read -r kind a b c d; do
    [ "$kind" = "feature" ] && echo "feature|$a|$b|$c|$d"
  done < "$MANIFEST"
  while IFS='|' read -r kind a b; do
    [ "$kind" = "preset" ] && echo "preset|$a|$b"
  done < "$MANIFEST"

  while IFS='|' read -r kind id file req title; do
    [ "$kind" = "module" ] || continue
    [ -f "$PATCHSET/$file" ] || continue
    paths=$(grep '^+++ b/' "$PATCHSET/$file" | sed -e 's|^+++ b/||' -e 's/[[:space:]]*$//' | sort | paste -sd' ' -)
    count=$(grep -c '^diff --git ' "$PATCHSET/$file")
    echo "module|$id|$file|${req:--}|$count|$(hash "$PATCHSET/$file")|$paths"
  done < "$MANIFEST"

  emit_script() {
    local path=$1 what=$2 how=$3
    if [ -f "$ROOT/$path" ]; then
      echo "script|$path|$what|$how|$(hash "$ROOT/$path")"
    else
      echo "script|$path|$what|$how|-"
    fi
  }
  emit_script tools/apply.sh "one command: reset the worktree, replay, build, gates, install" "tools/apply.sh --preset full"
  emit_script tools/patch-app.sh "module selection, replay in manifest order, build, gates, install" "tools/patch-app.sh --preset full"
  emit_script tools/build-runtime-dll.sh "build Runtime and, for split releases, Core against the app's own assemblies" "tools/build-runtime-dll.sh <tree> <app> <out>"
  emit_script tools/install.sh "quit the game, check assembly layouts, back up, install and merge settings.json" "tools/install.sh --core <core.dll> --runtime <runtime.dll>"
  emit_script tools/restore.sh "restore the shipped Runtime and optional Core assemblies for this version" "tools/restore.sh"
  emit_script tools/save-original.sh "keep shipped assemblies after an app update, before patching" "tools/save-original.sh"
  emit_script tools/check-layout.sh "field layout gate; must print 'MonoBehaviour layout breaks: 0'" "tools/check-layout.sh <original dll> <new dll>"
  emit_script tools/check-translations.py "translation gate; must print 'translations OK'" "python3 tools/check-translations.py <tree>"
  emit_script tools/make-result-art.py "result page art for Simplified / Traditional (embedded at build)" "called by build-runtime-dll.sh"
  emit_script tools/make-dan-exam-art.py "dan page art for Simplified / Traditional (embedded at build)" "called by build-runtime-dll.sh"
  emit_script tools/make-font.py "rebuild FOT-OedKtrStdE.otf from the source font" "python3 tools/make-font.py"
  emit_script tools/make-declaration.sh "write this file" "tools/make-declaration.sh"
  emit_script tools/update-source.sh "rebase the patch work onto a newer upstream" "tools/update-source.sh"
  emit_script tools/fieldcheck/ "the layout gate's field differ (source)" "built on demand by check-layout.sh"

  if [ -f "$ROOT/play-preferences-$VERSION.patch" ]; then
    echo "artifact|play-preferences-$VERSION.patch|all modules as one patch, for a manual replay|$(hash "$ROOT/play-preferences-$VERSION.patch")"
  fi
  if [ -f "$ROOT/FOT-OedKtrStdE.otf" ]; then
    echo "artifact|FOT-OedKtrStdE.otf|Simplified / Traditional font, embedded into the DLL at build|$(hash "$ROOT/FOT-OedKtrStdE.otf")"
  fi

  echo "entry|apply everything and install|tools/apply.sh --preset full"
  echo "entry|build and check only|tools/apply.sh --preset full --no-install"
  echo "entry|what is installed now|tools/apply.sh --status"
  echo "entry|put the shipped DLL back|tools/apply.sh --restore --yes"
} > "$OUT"

echo "wrote $OUT"
