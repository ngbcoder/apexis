#!/usr/bin/env bash
# Build Apexis packages and refresh the local repository in repo/.
#
# Usage:
#   ./scripts/build.sh                # build every package under packages/
#   ./scripts/build.sh aapexis-base   # build only packages/aapexis-base/
#
# Default builds use makepkg directly. For a clean-chroot build
# (devtools), install the prerequisites and opt in:
#   sudo pacman -S devtools base-devel
#   APEXIS_CLEAN_CHROOT=1 ./scripts/build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1
REPO_DIR="repo"
REPO_NAME="${REPO_NAME:-apexis}"

if (( EUID == 0 )); then
  echo "error: do not run as root (makepkg refuses)" >&2
  exit 1
fi

targets=()
if (( $# > 0 )); then
  for arg in "$@"; do
    targets+=("packages/$arg")
  done
else
  for dir in packages/*/; do
    [[ -f "$dir/PKGBUILD" ]] && targets+=("${dir%/}")
  done
fi

if (( ${#targets[@]} == 0 )); then
  echo "error: no packages found" >&2
  exit 1
fi

mkdir -p "$REPO_DIR"

for pkgdir in "${targets[@]}"; do
  [[ -f "$pkgdir/PKGBUILD" ]] || { echo "error: no PKGBUILD in $pkgdir" >&2; exit 1; }
  echo "==> Building $pkgdir"
  rm -f "$pkgdir"/*.pkg.tar.*
  if [[ "${APEXIS_CLEAN_CHROOT:-0}" == 1 ]]; then
    command -v extra-x86_64-build >/dev/null || {
      echo "error: extra-x86_64-build not found; install devtools: sudo pacman -S devtools" >&2
      exit 1
    }
    (cd "$pkgdir" && extra-x86_64-build -r "$ROOT/build/chroot")
  else
    (cd "$pkgdir" && makepkg --cleanbuild --noconfirm)
  fi
  # Drop stale versions of this package from the repo dir, then copy only
  # package archives, not side files (e.g. *-namcap.log from clean-chroot
  # builds, which also match the *.pkg.tar.* glob).
  rm -f "$REPO_DIR"/"${pkgdir##*/}"-*.pkg.tar.*
  for f in "$pkgdir"/*.pkg.tar.*; do
    case "$f" in
      *.pkg.tar.zst|*.pkg.tar.xz|*.pkg.tar.gz|*.pkg.tar.bz2) cp -v "$f" "$REPO_DIR"/ ;;
    esac
  done
done

pkgfiles=()
for f in "$REPO_DIR"/*.pkg.tar.*; do
  case "$f" in
    *.pkg.tar.zst|*.pkg.tar.xz|*.pkg.tar.gz|*.pkg.tar.bz2) pkgfiles+=("$f") ;;
  esac
done
if (( ${#pkgfiles[@]} == 0 )); then
  echo "error: no package files in $REPO_DIR" >&2
  exit 1
fi

echo "==> Updating repository $ROOT/$REPO_DIR/$REPO_NAME.db.tar.gz"
(cd "$REPO_DIR" && repo-add "$REPO_NAME.db.tar.gz" "${pkgfiles[@]##*/}")
echo "Done. Local repo: $ROOT/$REPO_DIR"
