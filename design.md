# Design Document — Apexis OS

**Status**: Final v1.1  
**Date**: December 31, 2026  
**Author**: Nolan Bragan  

---

## 1. Vision

**Apexis OS** (short form: **Apexis**) is a personal, high-quality Arch-based Linux distribution designed as a **performance-oriented daily driver**. Inspired by projects like CachyOS, it remains clean, maintainable, and moderately opinionated—prioritizing responsiveness, deep user control, and a refined out-of-the-box experience on modern x86_64 hardware.

## 2. Goals & Non-Goals

### Primary Goals
* Excellent daily-driver experience focused on responsiveness and performance
* **Custom desktop environment** as the flagship default, with **GNOME** and **KDE Plasma** available as first-class alternatives
* Moderately opinionated defaults that are easy to override or swap
* Full Arch compatibility (official Arch repos and AUR remain first-class)
* Branded **Calamares** graphical installer
* Project-owned packages and configurations via a dedicated repository
* First-class support for the **CachyOS kernel**, **Flatpak**, **PipeWire**, **Btrfs + Snapper**, and **`apexis-connect`**

### Non-Goals
* Targeting complete beginners
* Multi-architecture support (ARM, etc.)
* Non-systemd init systems
* Heavy divergence from Arch ABI or packaging
* Fully immutable/atomic root (can be revisited later)

## 3. Technical Foundation

| Layer | Choice | Notes |
| :--- | :--- | :--- |
| **Base** | Arch Linux | Official repositories |
| **Package manager** | `pacman` + Apexis repo | Local during builds → GitHub Releases for public |
| **Init system** | `systemd` | Standard Arch/CachyOS stack |
| **Default Desktop** | **Custom Apexis Desktop** | Primary flagship experience |
| **Alternative DEs** | **GNOME** & **KDE Plasma** | Selectable at install time |
| **Installer** | **Calamares** | Graphical + branded |
| **Build system** | **Archiso** (`releng` base) | Official Arch ISO builder |
| **Kernel** | **CachyOS kernel** | Prebuilt `linux-cachyos` (+ stock Arch `linux` fallback) |
| **Audio** | **PipeWire** | Default audio stack |
| **Filesystem** | **Btrfs + Snapper** | Automatic snapshots (`snap-pac` + `btrfs-assistant`) |
| **Extra runtimes** | **Flatpak** | Enabled out of the box |
| **Device Integration** | **`apexis-connect`** | Continuity-style fork of `kdeconnect-kde` (Qt/C++) |
| **Architecture** | `x86_64` only | Modern desktops and laptops |

## 4. Desktop Experience

* **Default**: **Custom Apexis Desktop** — built around your preferred compositor/shell, tooling, and performance-oriented defaults.
* **Alternatives**: **GNOME** and **KDE Plasma**, curated with clean Apexis aesthetics so users can pick a traditional desktop environment directly in Calamares. *(Note: On GNOME, `apexis-connect` and `GSConnect` cannot run simultaneously.)*
* **Philosophy**: Moderately opinionated—sane, responsive defaults out of the box, with nothing locked down.

## 5. First-Class Features

* **CachyOS Kernel**: Performance-tuned kernel (`linux-cachyos` + headers, with optional LTS/stock fallback) integrated cleanly via repository.
* **Btrfs + Snapper**: Configured out of the box with `snap-pac` for automatic pre/post-`pacman` snapshots and `btrfs-assistant` for easy snapshot management and rollbacks.
* **`apexis-connect` (Continuity-Style Device Bridge)**: Fork of upstream `kdeconnect-kde` tuned for an effortless iPhone + Mac experience—zero-friction defaults, silent Universal Clipboard sync, AirDrop-style file sharing, top-bar battery/status integration, Handoff link/media controls, Find My ping, and a future Continuity Camera plugin (`v4l2loopback`). Stays protocol-compatible with the official KDE Connect iOS and Android apps.
* **PipeWire**: Pre-configured default audio/video stack.
* **Flatpak**: Enabled out of the box (Flathub ready).

## 6. Package & Configuration Strategy

All Apexis-specific packages live in a dedicated repository—built locally during ISO development and published via **GitHub Releases**. Prefer proper packages over raw `airootfs` file drops so system updates remain clean and maintainable.

### Metapackage Layout

| Package | Contents |
| :--- | :--- |
| `apexis-base` | Core configs, `/etc/os-release`, sysctl/systemd tweaks, PipeWire, Flatpak |
| `apexis-desktop-custom` | Default custom desktop stack, configs, and keybinds |
| `apexis-desktop-gnome` | GNOME + curated Apexis defaults |
| `apexis-desktop-plasma` | KDE Plasma + curated Apexis defaults |
| `apexis-connect` | Forked `kdeconnect-kde` daemon, CLI, UI, custom plugins, and systemd user unit |
| `apexis-kernel-cachyos` | CachyOS kernel, headers, and related boot config |
| `apexis-snapshots` | Snapper, `snap-pac`, `btrfs-assistant`, and Btrfs subvolume hooks |
| `apexis-calamares-config` | Branded Calamares installer configuration and netinstall/DE choices |

## 7. Installer

* **Primary**: **Calamares** (graphical, branded) offering:
  * Desktop selection: **Custom (default)**, **GNOME**, or **KDE Plasma**
  * **Btrfs + Snapper** recommended partitioning scheme
  * Clean Apexis OS branding and sensible defaults
* **Escape hatch**: `archinstall` / manual CLI install remains available on the live ISO.

## 8. Branding & Naming

* **Full Name**: **Apexis OS**
* **Short Name**: **Apexis** (stylized: `apexis`)
* **Aesthetic**: Clean, minimal, modern
* **Suggested Color Direction**: Deep slate/charcoal base (`#121417`) with an electric cyan/ice blue accent (`#38BDF8`), paired with a minimal geometric peak/"A" emblem.

## 9. Build, Hosting & Release Model

* **Model**: Rolling release, aligned with upstream Arch.
* **Hosting**: **GitHub Releases** for ISO images and public Apexis repository artifacts.
* **Workflow**:
  1. Build Apexis PKGBUILDs in a clean chroot → update local repository (`repo-add`)
  2. Build ISO using the **Archiso** profile
  3. Test ISO in QEMU/KVM and on real hardware
  4. Publish ISO and updated repo DB/packages to **GitHub Releases**

## 10. Maintenance Philosophy

* Stay close to upstream Arch.
* Prefer packaging and configuration packages over invasive patches.
* Keep builds reproducible, scripted, and single-maintainer friendly.