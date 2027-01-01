#!/usr/bin/env bash
# Build the Apexis OS ISO from this Archiso (releng-based) profile.
#
# Prerequisites:
#   sudo pacman -S archiso
#   sudo pacman-key --recv-keys F3B607488DB35A47 && sudo pacman-key --lsign-key F3B607488DB35A47
#     (CachyOS signing key, so the [cachyos] repo verifies in pacstrap
#      and in the live keyring Calamares installs with)
# Run as your normal user (only the final mkarchiso call uses sudo):
#   ./iso/build-iso.sh
#
# Missing Apexis packages are built first (clean chroot, except the
# kernel metapackage and calamares-config whose deps live outside the
# Arch repos — see packages/README.md), staged into
# airootfs/root/apexis-repo/ as a local pacman repo for the installer,
# then `mkarchiso` builds out/apexis-<version>-x86_64.iso.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

command -v mkarchiso >/dev/null || {
  echo "error: mkarchiso not found; install archiso: sudo pacman -S archiso" >&2
  exit 1
}

PKGS=(apexis-base apexis-snapshots apexis-desktop-custom apexis-desktop-cosmic apexis-desktop-gnome
      apexis-desktop-plasma apexis-connect calamares apexis-calamares-config
      apexis-kernel-cachyos)

for p in "${PKGS[@]}"; do
  if ls ../repo/"$p"-*.pkg.tar.zst >/dev/null 2>&1; then
    continue
  fi
  echo "==> Building missing package $p"
  case "$p" in
    apexis-kernel-cachyos)
      ../scripts/build.sh "$p"
      ;;
    apexis-calamares-config)
      # Depends on our own `calamares` package (not in Arch repos):
      # config-only package, build with makepkg --nodeps.
      (cd ../packages/apexis-calamares-config && makepkg --cleanbuild --nodeps --noconfirm)
      cp ../packages/apexis-calamares-config/*.pkg.tar.zst ../repo/
      (cd ../repo && repo-add apexis.db.tar.gz apexis-calamares-config-*.pkg.tar.zst)
      ;;
    *)
      APEXIS_CLEAN_CHROOT=1 ../scripts/build.sh "$p"
      ;;
  esac
done

echo "==> Staging local repo into airootfs/root/apexis-repo"
staging="airootfs/root/apexis-repo"
rm -rf "$staging"
mkdir -p "$staging"
cp ../repo/*.pkg.tar.zst "$staging"/
(cd "$staging" && repo-add apexis.db.tar.gz ./*.pkg.tar.zst)

cp pacman.conf airootfs/etc/pacman.conf

# Pre-initialize the live machine-id so systemd-firstboot does not
# block the boot on interactive prompts in the installer environment.
if [ ! -s airootfs/etc/machine-id ]; then
  mkdir -p airootfs/etc
  head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > airootfs/etc/machine-id
  echo >> airootfs/etc/machine-id
fi

# CachyOS public key for the live keyring, imported at boot by
# apexis-cachyos-key.service so Calamares can verify [cachyos] packages.
_keyfile="airootfs/usr/share/apexis/cachyos.gpg"
if [ ! -f "$_keyfile" ]; then
  echo "==> Fetching CachyOS signing key"
  mkdir -p "$(dirname "$_keyfile")"
  _gpghome="$(mktemp -d)"
  chmod 700 "$_gpghome"
  GNUPGHOME="$_gpghome" gpg --batch --keyserver hkps://keys.openpgp.org --recv-keys F3B607488DB35A47
  GNUPGHOME="$_gpghome" gpg --export F3B607488DB35A47 > "$_keyfile"
  rm -rf "$_gpghome"
fi

for d in efiboot syslinux; do
  if [ ! -d "$d" ]; then
    cp -r "/usr/share/archiso/configs/releng/$d" .
  fi
done

# mkarchiso's pacstrap resolves file:// repos against the host root, so
# for the build only, point [apexis] at the staging dir's host path.
# The committed/live config keeps file:///root/apexis-repo (correct
# inside the live system, where Calamares uses it).
_pacman_backup="$(mktemp)"
cp pacman.conf "$_pacman_backup"
trap 'cp "$_pacman_backup" pacman.conf; rm -f "$_pacman_backup"' EXIT
sed -i "s|Server = file:///root/apexis-repo|Server = file://$PWD/airootfs/root/apexis-repo|" pacman.conf
# Note: mkarchiso reuses ./work; after a failed pacstrap, clean it as
# root first (sudo rm -rf work) — files there are root-owned.

echo "==> Building ISO with mkarchiso (sudo)"
sudo mkarchiso -v -o out .
ls -lh out/*.iso
