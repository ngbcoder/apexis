# Apexis OS

Apexis OS (short form: Apexis) is a personal, high-quality Arch-based Linux distribution built as a performance-oriented daily driver. It ships a custom Rust desktop compositor as its flagship desktop, with GNOME and KDE Plasma available as alternatives, and includes a branded Calamares installer.

## Repository layout

- `desktop/` — Rust desktop compositor (`apexis-desktop` / `apexis-compositor`)
- `packages/` — PKGBUILDs for project-owned packages (`apexis-base`, `apexis-connect`, desktop variants, kernel, snapshots, Calamares config)
- `iso/` — archiso profile for building the live/install ISO
- `scripts/` — build helpers (`build.sh`)
- `design.md` — design document (v1.1)
- `milestones.md` — development milestones
- `PROGRESS.md` — progress notes

## Building packages

```sh
./scripts/build.sh
```

Set `APEXIS_CLEAN_CHROOT=1` to build inside a clean chroot via devtools.

## Building the ISO

```sh
cd iso && ./build-iso.sh
```

## License

See `LICENSES/` (where applicable) and individual package licenses. Design assets: MPL-2.0. Other components: GPL-2.0-or-later.
README.md