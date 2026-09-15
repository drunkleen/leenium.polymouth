<div align="center">

<img src="https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/LEENIUM.png" width="250" alt="Leenium logo" />


A [Plymouth](https://gitlab.freedesktop.org/plymouth/plymouth) boot splash built from the shared [Leenium palette](https://github.com/drunkleen/leenium.omarchy): the LEENIUM logo over a deep slate background with a minimal teal "Arc Pulse" spinner.

Hosted under `github.com/drunkleen/leenium.polymouth`.

[![Leenium Plymouth preview](/drunkleen/leenium.polymouth/raw/master/assets/preview.png)](/drunkleen/leenium.polymouth/blob/master/assets/preview.png)

## Color Palette

Role | Hex
-----|-----
Background | `#0b1113`
Accent (Teal) | `#33b8a8`
Cyan | `#59d6c5`
Emerald | `#4dba7a`
Blue | `#5e9bff`
Foreground | `#d8e3e0`
Yellow | `#d9c76b`
Red | `#e16f73`

## What It Does

- Deploys the full LEENIUM splash to `/usr/share/plymouth/themes/leenium/`
  (script-module theme: logo, LUKS password entry with lock + bullets, and the
  "Arc Pulse" activity spinner — no fake progress bar).
- Sets it as the Plymouth default theme.
- Regenerates the initramfs so the splash is available before the rootfs mounts.

## Requirements

- [Plymouth](https://www.freedesktop.org/wiki/Software/Plymouth/) installed and
  enabled for your boot system. It is **not** auto-installed; the installer
  prints the exact package command for your distro if it is missing.
- The theme uses the `script` module (standard on all mainstream distros).
- `Cantarell` is preferred for on-screen text; without it the font falls back
  to the Plymouth default.

## Install

### Generic Linux (Arch, Debian/Ubuntu, Fedora/RHEL, openSUSE, ...)

```bash
git clone https://github.com/drunkleen/leenium.polymouth.git
cd leenium.polymouth
sudo ./install.sh
```

Dry run:

```bash
sudo ./install.sh --dry-run
```

The installer detects your distro and initramfs tooling automatically
(`update-initramfs -u` on Debian/Ubuntu, `mkinitcpio -P` on Arch,
`dracut -f` on Fedora/RHEL, `mkinitrd` on openSUSE).

### Omarchy

```bash
git clone https://github.com/drunkleen/leenium.polymouth.git
cd leenium.polymouth
sudo ./install-omarchy.sh
```

Dry run:

```bash
sudo ./install-omarchy.sh --dry-run
```

The Omarchy installer rebuilds the initramfs the same way
`omarchy plymouth set` does (`limine-mkinitcpio` when present, else
`mkinitcpio -P`).

> Note: a later `omarchy plymouth set-by-theme <theme>` switches the default
> back to the stock recolored Omarchy splash. Re-run `install-omarchy.sh` to
> restore the full LEENIUM theme.

## Uninstall

```bash
# Restore a stock theme first (e.g. spinner, bgrt, or omarchy on Omarchy)
sudo plymouth-set-default-theme spinner
# Remove the theme directory
sudo rm -rf /usr/share/plymouth/themes/leenium
# Regenerate your initramfs
#   update-initramfs -u    # Debian/Ubuntu
#   mkinitcpio -P          # Arch (or: limine-mkinitcpio on Omarchy)
#   dracut -f              # Fedora/RHEL
#   mkinitrd               # openSUSE
```

## Development

- `theme/` — the portable theme payload (descriptor, script, PNGs) shared by
  both installers.
- `preview.sh` — renders `assets/preview.png` (requires ImageMagick):

  ```bash
  ./preview.sh
  ```

## The Leenium Ecosystem

Leenium is a unified dark desktop environment built around the same color
palette. Alongside this Plymouth theme, the project ships matching configs for:

- [**Firefox**](https://github.com/drunkleen/leenium.firefox) - browser theme extension
- [**Ghidra**](https://github.com/drunkleen/leenium.ghidra) - reverse engineering framework theme
- [**Hyprlock**](https://github.com/drunkleen/leenium.hyprlock) - hyprland lockscreen
- [**Limine**](https://github.com/drunkleen/leenium.limine) - BootLoader
- [**Neovim**](https://github.com/drunkleen/leenium.nvim) - syntax highlights and UI elements
- [**Omarchy**](https://github.com/drunkleen/leenium.omarchy) - desktop theme bundle
- [**OpenCode**](https://github.com/drunkleen/leenium.opencode) - terminal-first theme
- [**VS Code**](https://github.com/drunkleen/leenium.vscode) - editor theme and UI palette
- [**Waybar**](https://github.com/drunkleen/leenium.waybar) - editor theme and UI palette

Visit [github.com/drunkleen](https://github.com/drunkleen) or [leenium.drunkleen.com](https://leenium.drunkleen.com/) to explore the full setup.

[![Leenium footer](https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/footer.png)](https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/footer.png)

Copyright © 2026-present [LEENIUM](https://github.com/drunkleen)

[![License: MIT](https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=MIT&logoColor=d9e0ee&colorA=365156&colorB=33B8A8)](https://github.com/drunkleen/leenium.webpage/blob/master/LICENSE)