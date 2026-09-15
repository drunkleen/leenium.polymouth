<div align="center">

<img src="https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/LEENIUM.png" width="250" alt="Leenium logo" />

**A Plymouth boot splash built from the shared Leenium palette.**

Hosted under `github.com/drunkleen/leenium.polymouth`.

<img src="./assets/preview.png" width="95%" alt="Leenium Plymouth preview" />

</div>

---

## What It Does

- Deploys the full LEENIUM splash to `/usr/share/plymouth/themes/leenium/`
  (script-module theme: logo, LUKS password entry with lock + bullets, and the
  "Arc Pulse" activity spinner — no fake progress bar).
- Sets it as the Plymouth default theme.
- Regenerates the initramfs so the splash is available before the rootfs mounts.

---

## Color Palette

| Role | Hex | Swatch |
|---|---|---|
| Background | `#0b1113` | ![](https://placehold.co/16x16/0b1113/0b1113.png) |
| Panel | `#11191c` | ![](https://placehold.co/16x16/11191c/11191c.png) |
| Popup | `#182326` | ![](https://placehold.co/16x16/182326/182326.png) |
| Line / Border | `#223033` | ![](https://placehold.co/16x16/223033/223033.png) |
| Active | `#304144` | ![](https://placehold.co/16x16/304144/304144.png) |
| Selection | `#365156` | ![](https://placehold.co/16x16/365156/365156.png) |
| Foreground | `#d8e3e0` | ![](https://placehold.co/16x16/d8e3e0/d8e3e0.png) |
| Muted | `#718688` | ![](https://placehold.co/16x16/718688/718688.png) |
| Accent (Teal) | `#33b8a8` | ![](https://placehold.co/16x16/33b8a8/33b8a8.png) |
| Cyan | `#59d6c5` | ![](https://placehold.co/16x16/59d6c5/59d6c5.png) |
| Emerald | `#4dba7a` | ![](https://placehold.co/16x16/4dba7a/4dba7a.png) |
| Sea Bright | `#67cf94` | ![](https://placehold.co/16x16/67cf94/67cf94.png) |
| Type | `#71e4d8` | ![](https://placehold.co/16x16/71e4d8/71e4d8.png) |
| Warn | `#d9c76b` | ![](https://placehold.co/16x16/d9c76b/d9c76b.png) |
| Warn Bright | `#efd45e` | ![](https://placehold.co/16x16/efd45e/efd45e.png) |
| Orange | `#f4a259` | ![](https://placehold.co/16x16/f4a259/f4a259.png) |
| Error | `#e16f73` | ![](https://placehold.co/16x16/e16f73/e16f73.png) |
| Error Soft | `#f08787` | ![](https://placehold.co/16x16/f08787/f08787.png) |
| Blue | `#5e9bff` | ![](https://placehold.co/16x16/5e9bff/5e9bff.png) |
| Void | `#020405` | ![](https://placehold.co/16x16/020405/020405.png) |
| Sidebar | `#0e1518` | ![](https://placehold.co/16x16/0e1518/0e1518.png) |
| Card | `#141e21` | ![](https://placehold.co/16x16/141e21/141e21.png) |
| Floating | `#1d2a2d` | ![](https://placehold.co/16x16/1d2a2d/1d2a2d.png) |

---

## Requirements

- Plymouth installed and enabled for your boot system. It is **not** auto-installed; the installer prints the exact package command for your distro if it is missing.
- The theme uses the `script` module (standard on all mainstream distros).
- `Cantarell` is preferred for on-screen text; without it the font falls back to the Plymouth default.

---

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

The installer detects your distro and initramfs tooling automatically (`update-initramfs -u` on Debian/Ubuntu, `mkinitcpio -P` on Arch, `dracut -f` on Fedora/RHEL, `mkinitrd` on openSUSE).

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

The Omarchy installer rebuilds the initramfs the same way `omarchy plymouth set` does (`limine-mkinitcpio` when present, else `mkinitcpio -P`).

> Note: a later `omarchy plymouth set-by-theme <theme>` switches the default back to the stock recolored Omarchy splash. Re-run `install-omarchy.sh` to restore the full LEENIUM theme.

---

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

---

## Development

- `theme/` — the portable theme payload (descriptor, script, PNGs) shared by both installers.
- `preview.sh` — renders `assets/preview.png` (requires ImageMagick):

```bash
./preview.sh
```

---

## The Leenium Ecosystem

Leenium is a unified dark desktop environment built around the shared palette. Explore the full ecosystem at [leenium.drunkleen.com](https://leenium.drunkleen.com).

<img src="https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/footer.png" width="100%" alt="Leenium footer" />

<p align="center">
    Copyright &copy; 2026-present <a href="https://github.com/drunkleen" target="_blank">LEENIUM</a>
</p>
<p align="center">
    <a href="https://github.com/drunkleen/leenium.webpage/blob/master/LICENSE">
        <img src="https://img.shields.io/static/v1.svg?style=for-the-badge&label=License&message=MIT&logoColor=d9e0ee&colorA=365156&colorB=33B8A8"/>
    </a>
</p>