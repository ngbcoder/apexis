# Milestones — Apexis OS

**Status**: Draft derived from `design.md` v1.1  
**Date**: December 31, 2026

Ordered by dependency for a single maintainer. A milestone is done when
its exit criteria pass; later milestones may prototype earlier, but are
not complete until dependencies land.

---

## M1 — Packaging & Repository Foundation

*Design ref: §6, §9, §10*

- [x] PKGBUILD templates and clean-chroot build script (`§9` step 1)
- [x] Local repository workflow: build → `repo-add` → installable test repo
- [x] `apexis-base` skeleton package builds and installs cleanly
- [x] Repository layout documented (naming, versioning, metapackage conventions)

**Exit criteria:** A clean chroot produces an installable `apexis-base`
from the local repo, reproducibly, with no manual `airootfs` file drops.

*Progress (2026-12-31): scaffold landed — `packages/apexis-base`,
`packages/templates/`, `scripts/build.sh`, `packages/README.md`.
`./scripts/build.sh` verified: builds `apexis-base 0.1.0-1`, refreshes
`repo/apexis.db.tar.gz`, and the package installs/queries cleanly in a
fake root. The clean-chroot path (`APEXIS_CLEAN_CHROOT=1`, devtools
1.5.3 `extra-x86_64-build -r <dir>`, chroot under `build/chroot/`) was
verified end-to-end on 2026-12-31: package built inside the chroot,
namcap ran, checkpkg skipped (new package), repo DB refreshed. It
needs sudo (devtools re-execs via sudo). Exit criteria met.*

## M2 — Base System

*Design ref: §3, §5, §6 (`apexis-base`)*

- [x] `apexis-base`: `/etc/os-release`, sysctl/systemd tweaks
- [x] PipeWire pre-configured as default audio/video stack
- [x] Flatpak enabled out of the box, Flathub remote configured
- [x] Base config packages stay Arch-compatible and overridable

**Exit criteria:** Fresh Arch install + `apexis-base` gives a working
PipeWire/Flatpak system with Apexis branding.

*Progress (2026-12-31): `apexis-base` 0.2.0-1 — depends on `pipewire`,
`pipewire-pulse`, `wireplumber`, `flatpak`; ships
`/usr/lib/sysctl.d/99-apexis.conf` (override in `/etc/sysctl.d/`).
Branding: `/usr/lib/os-release` is owned by `filesystem`, so an install
scriptlet installs `/usr/share/apexis-base/os-release` over it, backing
up the original to `os-release.orig` and restoring it on removal
(verified by simulation in a temp root). No PipeWire/Flatpak config
files shipped: upstream packages enable the PipeWire sockets and ship
the Flathub remote (`/usr/share/flatpak/remotes.d/flathub.flatpakrepo`)
themselves — verified on the Garuda host. Clean-chroot build passes
(namcap only warns deps "may not be needed", expected for a
metapackage). Remaining: the literal fresh-install-on-hardware check
lands with the M6 ISO.*

## M3 — Kernel & Snapshots

*Design ref: §3, §5, §6 (`apexis-kernel-cachyos`, `apexis-snapshots`)*

- [x] `apexis-kernel-cachyos`: `linux-cachyos` + headers, stock `linux` fallback
- [x] `apexis-snapshots`: Btrfs subvolume layout, Snapper config
- [x] `snap-pac` pre/post-`pacman` snapshots; `btrfs-assistant` for rollback
- [ ] Snapshot rollback tested on a throwaway install/VM

**Exit criteria:** Kernel swap and snapshot rollback both work end-to-end
without manual intervention.

*Progress (2026-12-31): both packages built into the local repo.
`apexis-kernel-cachyos` 0.1.0-1 is a metapackage on the prebuilt
`linux-cachyos{,-headers}` from the CachyOS repository (enablement in
`packages/README.md`; Calamares automates it in M6); stock `linux`
coexists as fallback. It is built with the `makepkg` fallback —
clean-chroot builds cannot resolve CachyOS deps (devtools chroots use
Arch repos only; verified failure: `target not found: linux-cachyos`).
`apexis-snapshots` 0.1.0-1 depends on `snapper`/`snap-pac`/
`btrfs-assistant` (snap-pac ships its own alpm hooks) and its scriptlet
installs the Snapper `root` config to `/etc/snapper/configs/root` only
if absent (verified by simulation). Subvolume *layout* creation is the
installer's job (M6). The rollback VM test remains open — virt-manager
is now installed on the host; test against a throwaway install (or the
M6 ISO).* 

## M4 — Desktops

*Design ref: §2, §4, §6 (`apexis-desktop-*`)*

- [x] **Decide flagship compositor/shell** for the custom desktop
      (unnamed in `design.md` §4 — blocks `apexis-desktop-custom`)
- [x] `apexis-desktop-custom`: desktop stack, configs, keybinds
- [x] `apexis-desktop-gnome`: GNOME + curated Apexis defaults
      (note: GSConnect must not run alongside `apexis-connect`)
- [x] `apexis-desktop-plasma`: KDE Plasma + curated Apexis defaults
- [ ] `apexis-desktop-rust`: from-scratch Rust Wayland DE (compositor + shell), coexists; flagship swap deferred
- [ ] `apexis-compositor`: Smithay compositor (outputs, input, XDG/layer shell, window management, keybinds)
  - [ ] Outputs + basic rendering
    - [ ] Init smithay backend (winit for dev)
    - [ ] Create output, handle resize
    - [ ] Render solid color background
  - [ ] Input handling
    - [ ] Keyboard events
    - [ ] Pointer events
  - [ ] XDG shell window management
    - [ ] Toplevel create/commit
    - [ ] Focus + stacking
  - [ ] Layer shell
    - [ ] Layer surfaces
  - [ ] Keyboard shortcuts
    - [ ] Bind mod+key actions
- [ ] `apexis-shell`: bar, launcher, notifications, lock screen, settings (iced)

**Exit criteria:** Each desktop installs from its metapackage and boots
to a clean, curated session; defaults are easy to override.

*Progress (2026-12-31): flagship decided — KDE Plasma-based custom.
`apexis-desktop-custom` 0.1.0-1: Plasma core stack (explicit deps —
`plasma`/`gnome` are package *groups* now, not metapackages; lists
derived from `pacman -Sg`, archinstall-style) + `org.aapexis.desktop`
look-and-feel (`Apexis.colors` derived from BreezeDark using the §8
palette `#121417`/`#38BDF8`, defaults selecting Breeze widgets/icons
with the Apexis scheme) + `/etc/xdg/kdedefaults/` (default
LookAndFeelPackage, plus three KWin binds — Fullscreen `Meta+F`, Grow
Horizontal/Vertical — using action names verified in the host
`kglobalshortcutsrc`). Conflicts with `-plasma` (both ship
`kdedefaults/kdeglobals`). `apexis-desktop-plasma` 0.1.0-1: same core
stack, stock BreezeDark default. `apexis-desktop-gnome` 0.1.0-1: GNOME
core stack (no GSConnect — `apexis-connect` supersedes it in M5) +
gschema override `color-scheme=prefer-dark` (compiled against host
schemas; `gsettings` reports `prefer-dark`). All defaults are
kdedefaults/gschema overrides, i.e. user-overridable. All three
clean-chroot builds pass (full stacks resolve and install in-chroot).
Pending: boot-to-session VM test (with the M6 ISO).*

## M5 — `apexis-connect` MVP

*Design ref: §3, §5, §6 (`apexis-connect`)*

- [x] Fork `kdeconnect-kde`; protocol-compatible with official iOS/Android apps
- [x] Daemon + CLI + UI + systemd user unit packaged as `apexis-connect`
- [x] MVP plugins: silent Universal Clipboard, AirDrop-style file sharing,
      top-bar battery/status, Handoff link/media controls, Find My ping
- [ ] Continuity Camera (`v4l2loopback`) — post-MVP

**Exit criteria:** iPhone pairing works with zero-friction defaults and
the MVP plugins sync without manual steps.

*Progress (2026-12-31): fork `ngbcoder/apexis-connect` (pre-existing)
synced to upstream master `5ecf563`, plus one Apexis commit `2979730`
adding `apexis-connect.service` (systemd user unit) and a user preset
to the fork's daemon module — wire protocol/D-Bus untouched, so
official iOS/Android apps remain compatible. `apexis-connect`
27.03.70-1 builds from the fork at that pinned commit in a clean
chroot (exit 0; namcap warnings only, same class as upstream),
`provides=('kdeconnect')`, conflicts with stock `kdeconnect`/
`kdeconnect-no-mdns`. Contains daemon, CLI, GUI, indicator, SMS and
31 plugins. The MVP plugin list maps to upstream plugins verified
`EnabledByDefault: true` in the fork source (clipboard, battery,
findmyphone, share) plus the upstream plasmoid (battery/status) and
`mpriscontrol` (media). Custom Handoff/macOS controls and Continuity
Camera remain future plugin work (they need device-side protocol/app
work beyond the Linux daemon). Not yet done: end-to-end pairing test
against a physical iPhone (no iOS device in the build environment) —
exit criteria stay open until that manual test passes.*

## M6 — ISO & Installer

*Design ref: §3, §7, §9 steps 2–3 (`apexis-calamares-config`)*

- [x] Archiso (`releng`-based) profile builds a bootable live ISO
- [x] Branded Calamares: desktop selection (Custom default / GNOME / Plasma)
- [x] Recommended Btrfs + Snapper partitioning scheme in Calamares
- [x] `archinstall` / manual CLI install available as escape hatch on live ISO
- [ ] ISO tested in QEMU/KVM and on real hardware

**Exit criteria:** Live ISO installs Apexis with any of the three
desktops, on both VM and real hardware.

*Progress (2026-12-31): `iso/` profile + `apexis-calamares-config`
package + vendored `calamares` 3.4.2 package (from AUR PKGBUILD) built
into the local repo. ISO builds: `iso/out/apexis-2027.01.01-x86_64.iso`
(2.2G, zstd squashfs — xz was OOM-killed once at 20%). Live system
auto-logs in (SDDM, sysusers-created `apexis` live user) to Plasma
with Calamares autostart; live keyring gets the CachyOS key via a
boot-time import service (key generated by `build-iso.sh`). Verified:
initramfs grew 38M→58M with archiso hooks running in the build log
(`mkinitcpio-archiso` + releng `mkinitcpio.conf.d/archiso.conf` overlay
— both were initially missing); all Calamares YAML configs parse;
shellprocess `pacman.conf` additions simulated; packages module
installs base + stock-fallback-resolved `linux-cachyos` from the
CachyOS repo (live `[cachyos]` uses direct `Server=`; target uses
`Include` + `cachyos-keyring`/`cachyos-mirrorlist` packages).
Known cosmetics: `nbd-client` missing (PXE-NBD only; `nbd` package
added for the next build), in-chroot `autodetect` mkinitcpio error
(harmless — archiso hooks mount the rootfs). Pending: actual VM
install test in virt-manager (UEFI) by hand, then real hardware —
this also unblocks the M3 rollback test (test on the installed VM)
and the M5 iPhone pairing test needs a physical phone.*

## M7 — Release v1

*Design ref: §9 step 4, §10*

- [ ] Publish ISO + repo DB/packages to GitHub Releases
- [ ] Supported install/update/rollback path documented for users
- [ ] Known-issues list from M6 hardware testing cleared or tracked

**Exit criteria:** First public rolling-release artifacts are live on
GitHub Releases and installable/upgradeable by a third party.
