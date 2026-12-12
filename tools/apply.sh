#!/bin/bash
# One entry point: put the patch set for the installed OurTaikoPlay into the app.
#
#   tools/apply.sh                     # full preset: clean worktree, replay, build, gates, install
#   tools/apply.sh --preset core       # full preset for the installed version
#   tools/apply.sh --no-install        # build and check only
#   tools/apply.sh --launch            # install, then start the app
#   tools/apply.sh --status            # is the installed DLL original or patched?
#   tools/apply.sh --restore --yes     # put the shipped DLL back
#
# The version worktree under tools/build/source-<version> is a build artefact. It is reset to the
# manifest's base commit on every run, and a dirty tree is first saved as
# tools/build/source-<version>.dirty-<stamp>.patch, so a later session always starts from a known
# state instead of "the source tree has local changes".
#
# Everything else (module selection, build, layout / translation gates, settings merge) is
# tools/patch-app.sh, which this script calls.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/.." && pwd)

APP=/Applications/OurTaikoPlay.app
PRESET=full
PRESET_SET=0
INSTALL=1
LAUNCH=0
STATUS=0
RESTORE=0
ASSUME_YES=0
FETCH_BASE=1
EXTRA=()

say() { printf '%s\n' "$*"; }
step() { printf '\n== %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() { sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --app) APP=$2; shift 2 ;;
    --preset) PRESET=$2; PRESET_SET=1; shift 2 ;;
    --feature|--features|--with|--without) EXTRA+=("$1" "$2"); shift 2 ;;
    --no-install) INSTALL=0; shift ;;
    --launch) LAUNCH=1; shift ;;
    --status) STATUS=1; shift ;;
    --restore) RESTORE=1; shift ;;
    --yes) ASSUME_YES=1; shift ;;
    --no-fetch) FETCH_BASE=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1 (try --help)" ;;
  esac
done

[ -d "$APP" ] || die "no app at $APP"
VERSION=$(defaults read "$APP/Contents/Info.plist" CFBundleShortVersionString 2>/dev/null || echo unknown)
[ "$VERSION" != unknown ] || die "no CFBundleShortVersionString in $APP"

if [ "$STATUS" = 1 ]; then
  exec "$HERE/patch-app.sh" --app "$APP" --status
fi
if [ "$RESTORE" = 1 ]; then
  args=(--app "$APP" --restore)
  [ "$ASSUME_YES" = 1 ] && args+=(--yes)
  exec "$HERE/patch-app.sh" "${args[@]}"
fi

PATCHSET=$ROOT/patches/$VERSION
[ -f "$PATCHSET/manifest.txt" ] || die "no patch set for $VERSION (looked in $PATCHSET)"
BASE=$(awk -F'|' '$1=="base"{print $2; exit}' "$PATCHSET/manifest.txt")
[ -n "$BASE" ] || die "no base| line in $PATCHSET/manifest.txt"

# An explicit --feature / --with picks its own modules; otherwise the preset is used.
if [ "$PRESET_SET" = 0 ] && [ ${#EXTRA[@]} -gt 0 ]; then PRESET=; fi

step "prepare"
say "app       $APP ($VERSION)"
say "patch set $PATCHSET"
say "base      $BASE"

TREE=$ROOT/tools/build/source-$VERSION
FRESH=0
if [ ! -d "$TREE/.git" ]; then
  SRC=$ROOT/../OurTaikoPlay
  [ -d "$SRC/.git" ] || die "no worktree at $TREE and no source repo at $SRC"
  say "creating  $TREE from $SRC"
  GIT_LFS_SKIP_SMUDGE=1 git clone -q --no-checkout "$SRC" "$TREE"
  FRESH=1
fi

SRC=$ROOT/../OurTaikoPlay
UPSTREAM_URL=$(git -C "$SRC" remote get-url upstream 2>/dev/null || echo https://github.com/OurTaiko/OurTaikoPlay.git)
git -C "$TREE" remote get-url upstream >/dev/null 2>&1 \
  || git -C "$TREE" remote add upstream "$UPSTREAM_URL"
if ! git -C "$TREE" rev-parse --verify "$BASE^{commit}" >/dev/null 2>&1; then
  [ "$FETCH_BASE" = 1 ] || die "commit $BASE is not in $TREE; rerun without --no-fetch"
  say "fetch     upstream history needed for $BASE"
  git -C "$TREE" -c http.proxy= -c https.proxy= -c http.version=HTTP/1.1 fetch upstream main --tags
fi
git -C "$TREE" rev-parse --verify "$BASE^{commit}" >/dev/null 2>&1 \
  || die "commit $BASE is not available in $TREE after fetching upstream/main"

if [ "$FRESH" = 0 ] && [ -n "$(git -C "$TREE" status --porcelain)" ]; then
  SAVE=$TREE.dirty-$(date +%Y%m%d-%H%M%S).patch
  # Staged against HEAD so new (untracked) files a hand edit added are kept too.
  git -C "$TREE" add -A >/dev/null 2>&1 || true
  git -C "$TREE" diff --cached HEAD > "$SAVE" || true
  say "dirty tree saved to $SAVE"
  # Keep the three newest; the tree is reproducible from the patch set anyway.
  for old in $(ls -1t "$TREE".dirty-*.patch 2>/dev/null | tail -n +4); do rm -f "$old"; done
fi
# A --no-checkout clone starts with an empty worktree, which would look like thousands of
# deleted files; this fills it in (and is a no-op for a tree that already sits on the base).
GIT_LFS_SKIP_SMUDGE=1 git -C "$TREE" reset --hard -q "$BASE"
git -C "$TREE" clean -fdq
say "tree      $TREE (reset to $(git -C "$TREE" rev-parse --short "$BASE"))"

# The result / dan art scripts read real PNGs. Older releases store these under Art/;
# newer releases keep the same skin assets in the DefaultSkin submodule. In that layout,
# expose the submodule's Graphics directory at the legacy build-helper path in this ignored
# worktree only, then hydrate the selected LFS assets from that submodule's own remote/cache.
ASSET_ROOT=Assets/OurTaiko/Art
LFS_REPO=$TREE
SKIN_SUBMODULE=Assets/OurTaiko/DefaultSkin
if [ -f "$TREE/.gitmodules" ] && \
  git -C "$TREE" config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null \
    | grep -q " $SKIN_SUBMODULE$"; then
  step "prepare default skin assets"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$TREE" -c http.proxy= -c https.proxy= \
    submodule update --init "$SKIN_SUBMODULE"
  LFS_REPO=$TREE/$SKIN_SUBMODULE
  ASSET_ROOT=$SKIN_SUBMODULE/Graphics
  if [ ! -e "$TREE/Assets/OurTaiko/Art" ]; then
    ln -s DefaultSkin/Graphics "$TREE/Assets/OurTaiko/Art"
  fi
fi

LFS_PATHS=("$ASSET_ROOT/result" "$ASSET_ROOT/dan_select" \
  "$ASSET_ROOT/dan_result" "$ASSET_ROOT/game")
if git -C "$LFS_REPO" lfs version >/dev/null 2>&1; then
  git -C "$LFS_REPO" lfs checkout -- "${LFS_PATHS[@]}" >/dev/null 2>&1 || true
  POINTER=$(find "${LFS_PATHS[@]/#/$LFS_REPO/}" \
    -type f -name '*.png' -exec grep -l -m1 '^version https://git-lfs.github.com/spec/v1$' {} + 2>/dev/null | head -1 || true)
  if [ -n "$POINTER" ]; then
    if [ "$FETCH_BASE" = 1 ]; then
      say "fetch     LFS artwork used by the patch"
      if [ "$LFS_REPO" = "$TREE" ]; then
        LFS_REMOTE=upstream
        LFS_INCLUDE="$ASSET_ROOT/result/**,$ASSET_ROOT/dan_select/**,$ASSET_ROOT/dan_result/**,$ASSET_ROOT/game/**"
      else
        LFS_REMOTE=origin
        LFS_INCLUDE="Graphics/result/**,Graphics/dan_select/**,Graphics/dan_result/**,Graphics/game/**"
      fi
      env -u HTTPS_PROXY -u https_proxy -u HTTP_PROXY -u http_proxy \
        git -C "$LFS_REPO" -c http.proxy= -c https.proxy= lfs pull "$LFS_REMOTE" \
          --include="$LFS_INCLUDE"
      git -C "$LFS_REPO" lfs checkout -- "${LFS_PATHS[@]}" >/dev/null 2>&1 || true
      POINTER=$(find "${LFS_PATHS[@]/#/$LFS_REPO/}" \
        -type f -name '*.png' -exec grep -l -m1 '^version https://git-lfs.github.com/spec/v1$' {} + 2>/dev/null | head -1 || true)
    fi
    [ -z "$POINTER" ] || die "LFS artwork is missing from the local cache; rerun without --no-fetch"
  fi
fi

args=(--app "$APP" --source "$TREE" --patchset "$PATCHSET" --no-fetch)
[ -n "$PRESET" ] && args+=(--preset "$PRESET")
[ "$INSTALL" = 1 ] || args+=(--no-install)
[ "$LAUNCH" = 1 ] && args+=(--launch)
[ ${#EXTRA[@]} -gt 0 ] && args+=("${EXTRA[@]}")

exec "$HERE/patch-app.sh" "${args[@]}"
