# Packages — layout and conventions

All Apexis-specific packages live here, one directory per package
(`design.md` §6). Proper packages only — no raw `airootfs` file drops.

```
packages/
  templates/                 PKGBUILD templates (metapackage / source)
  aapexis-base/              first package: base deps, sysctl, os-release
  apexis-kernel-cachyos/     metapackage: prebuilt CachyOS kernel deps
  apexis-snapshots/          Snapper config for Btrfs snapshots
  apexis-desktop-custom/     flagship: Plasma + Apexis look-and-feel
  apexis-desktop-plasma/     alternative: stock Plasma (BreezeDark)
  apexis-desktop-cosmic/     alternative: COSMIC (cosmic-epoch submodule)
  apexis-desktop-gnome/      alternative: GNOME (prefer-dark)
  apexis-connect/            KDE Connect fork: daemon, CLI, UI, plugins
  <pkgname>/PKGBUILD         one directory per package
scripts/build.sh             build packages + refresh local repo
repo/                        local repository output (gitignored)
```

## Naming

- `pkgname` is `apexis-<component>`, lowercase with hyphens
  (e.g. `apexis-base`, `apexis-desktop-gnome`, `apexis-connect`).
- Directory name under `packages/` matches `pkgname`.

## Versioning

- Rolling release, aligned with upstream Arch (`design.md` §9).
- Config/metapackages start at `pkgver=0.1.0`; bump `pkgver` when the
  shipped content changes materially, increment `pkgrel` for packaging
  fixes, and reset `pkgrel=1` on a `pkgver` bump.
- Source packages use their upstream version as `pkgver`.

## Architecture & licenses

- `arch=('any')` for metapackages/config-only packages;
  `arch=('x86_64')` for compiled packages (Apexis targets x86_64 only).
- `license=('GPL-2.0-or-later')` unless a package's upstream says otherwise.

## Adding a package

1. Copy the matching template from `templates/` into `packages/<pkgname>/PKGBUILD`.
2. Fill in the placeholders; keep `depends`/`makedepends` honest.
3. Build and add it to the local repo (below).

## Building

Prerequisites: `base-devel` (`makepkg`, `repo-add`).

```sh
./scripts/build.sh                  # all packages
./scripts/build.sh aapexis-base     # one package
```

This builds each PKGBUILD and runs `repo-add` to refresh
`repo/apexis.db.tar.gz` (`design.md` §9 step 1).

For a clean-chroot build, also install `devtools` and opt in
(requires sudo on first run to set up the chroot under `build/chroot/`):

```sh
sudo pacman -S devtools base-devel
APEXIS_CLEAN_CHROOT=1 ./scripts/build.sh
```

The clean-chroot path was verified end-to-end on 2026-12-31
(devtools 1.5.3); it requires sudo (devtools re-execs via sudo — add a
narrow `NOPASSWD:` sudoers rule for `extra-x86_64-build` to run it
non-interactively). The default `makepkg` build is also verified.

## CachyOS repository (kernel package)

`apexis-kernel-cachyos` depends on the prebuilt `linux-cachyos` and
`linux-cachyos-headers` packages, which live in the CachyOS repository
(not Arch's). Before installing it, enable that repo by following the
official instructions:
https://wiki.cachyos.org/cachyos_repositories/how_to_add_cachyos_repo
(keyring + mirrorlist, `[cachyos]` above the Arch repositories).
Calamares will do this during ISO installs (M6). The stock Arch
`linux` kernel can be installed alongside as a fallback.

Build note: the clean-chroot build cannot resolve CachyOS packages
(devtools chroots use Arch repos only), so build this one package with
the default mode: `./scripts/build.sh apexis-kernel-cachyos`.

## Using the local repo

Add to `/etc/pacman.conf` on a test system (absolute path required):

```ini
[apexis]
Server = file:///path/to/apexis/repo
```

Then `sudo pacman -Sy aapexis-base`. The repo is unsigned for local
development; signing is a release-time decision.
