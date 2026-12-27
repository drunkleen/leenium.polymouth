<div align="center">

<img src="https://raw.githubusercontent.com/drunkleen/leenium.webpage/refs/heads/master/assets/LEENIUM.png" width="250" alt="Leenium logo" />

**A Plymouth boot splash built from the shared Leenium palette.**

Hosted under `github.com/drunkleen/leenium.polymouth`.

<img src="./assets/preview.png" width="95%" alt="Classic Plymouth preview" />

</div>

---

## What It Does

On Omarchy with `omarchy-splash`, the boot image uses the installed QuickShell
unlock screen with a centered logo up to 405 px wide and a rotating, round-ended arc.
The boot splash uses the [Leenium palette](https://leenium.drunkleen.com/palette.html)
independently of the desktop theme. Click the
eye or press Tab to reveal the password. Shift+Tab switches keyboard layouts
when several are configured. The desktop login screen stays unchanged.

Classic Plymouth (pictured above) uses the same spinner design and its own
masked keyboard prompt. It cannot provide the QuickShell mouse or reveal controls.

---

## Install

Run this from a terminal. The installer downloads the project, detects the active splash system and requests sudo to install the theme and rebuild the boot images.

```bash
curl -fsSL https://raw.githubusercontent.com/drunkleen/leenium.polymouth/master/install.sh | bash
```

Preview the installation without sudo or system changes.

```bash
curl -fsSL https://raw.githubusercontent.com/drunkleen/leenium.polymouth/master/install.sh | bash -s -- --dry-run
```

The one-liner tracks the current master branch and requires Bash, curl, tar and gzip. To inspect the code first or install from a local checkout, use the same installer offline.

```bash
git clone https://github.com/drunkleen/leenium.polymouth.git
cd leenium.polymouth
./install.sh --dry-run
./install.sh
```

| System | Installation path |
|---|---|
| Omarchy with `omarchy-splash` | QuickShell boot UI and Omarchy boot image rebuild |
| Arch and derivatives | Plymouth with mkinitcpio |
| Debian and Ubuntu | Plymouth with update-initramfs and support for default.plymouth alternatives |
| Fedora and RHEL | Plymouth with dracut |
| Other Linux systems | Detected supported tools, including mkinitrd |

Classic Plymouth requires an enabled boot splash and the Plymouth script plugin.
The installer leaves packages, kernel arguments and bootloader settings alone.
Systems with a read-only system partition or a custom boot pipeline may require manual integration.

On Omarchy the installer adds a mkinitcpio hook after `omarchy-splash`.
It edits only the boot image copy of Splash.qml. If a later rebuild encounters
an unrecognized layout, the hook warns and keeps the stock UI.

Run the same installer again to update. Restore the stock QuickShell boot screen
with `./install.sh --uninstall` or pass `--uninstall` to the piped installer with
`bash -s -- --uninstall`.

### Standalone Leenium Limine

When `/boot/EFI/LeeniumLimine` is present on an Omarchy QuickShell system,
the installer checks the signed menu against the Omarchy boot store before
and after rebuilding. It updates the existing `//Omarchy` kernel and initramfs
paths and hashes, enrolls the menu digest and signs the EFI loader with the
local sbctl key. It preserves snapshots, Windows entries and firmware order.
Backups of changed files go to `/var/tmp/leenium-limine-*`. Keep power connected
during the update. The two EFI files cannot be replaced atomically as a pair.

This supports same-kernel splash updates with Omarchy Type 1 boot entries.
It requires Python 3.11+, sbsigntools, the sbctl db key pair and either the
Limine CLI or bsdtar with the verified cached Arch Limine 12.11.3-1 package.
A kernel change requires a separate bootloader update. A non-root dry run may
skip the protected boot partition. Use `sudo ./install.sh --dry-run` from a
checkout to check the signed menu. This installer runs on demand and does
not monitor unrelated system updates.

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

## Uninstall classic Plymouth

```bash
# Restore an installed stock theme before removing Leenium.
if update-alternatives --query default.plymouth >/dev/null 2>&1; then
  sudo update-alternatives --remove default.plymouth /usr/share/plymouth/themes/leenium/leenium.plymouth
else
  sudo plymouth-set-default-theme spinner
fi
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

- `theme/` — the portable theme payload (descriptor, script, PNGs) for classic Plymouth. The Omarchy hook reuses its logo.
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