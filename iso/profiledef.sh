#!/usr/bin/env bash
# shellcheck disable=SC2034,SC2154
iso_name="apexis"
iso_label="APEXIS_$(date -u +%Y%m%d%H%M%S)"
iso_publisher="Apexis OS <https://github.com/ngbcoder/apexis>"
iso_application="Apexis OS Live Installer"
iso_version="$(date -u +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '5' '-b' '1M')
bootstrap_cache=false
file_permissions=(
  ["/home/apexis"]="1000:1000:755"
  ["/home/apexis/.config"]="1000:1000:755"
  ["/home/apexis/.config/autostart"]="1000:1000:755"
  ["/home/apexis/.config/autostart/calamares.desktop"]="1000:1000:644"
)
