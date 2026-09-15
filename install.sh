#!/usr/bin/env bash
# Installs the Leenium Plymouth boot theme on a generic Linux system
# (Arch, Debian/Ubuntu, Fedora/RHEL, openSUSE, ...).
#
# Usage:
#   sudo ./install.sh [--dry-run] [--dest-dir /usr/share/plymouth/themes/leenium] [--help]
#
# Detects the distro and initramfs tooling, installs the theme payload, sets it
# as the Plymouth default, and regenerates the initramfs.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── Leenium palette (true-color) ─────────────────────────────────────────────
C_ACCENT='\033[38;2;51;184;168m'    # #33b8a8
C_BRIGHT='\033[38;2;89;214;197m'    # #59d6c5
C_TEXT='\033[38;2;216;227;224m'     # #d8e3e0
C_MUTED='\033[38;2;113;134;136m'    # #718688
C_WARN='\033[38;2;217;199;107m'     # #d9c76b
C_ERROR='\033[38;2;225;111;115m'    # #e16f73
C_RST='\033[0m'

die()  { echo -e "${C_ERROR}error:${C_RST} ${C_TEXT}$*${C_RST}" >&2; exit 1; }
info() { echo -e "${C_MUTED}  ::${C_RST}  ${C_TEXT}$*${C_RST}"; }
ok()   { echo -e "${C_ACCENT}  ok${C_RST}  ${C_TEXT}$*${C_RST}"; }
warn() { echo -e "${C_WARN}warn:${C_RST}  ${C_TEXT}$*${C_RST}"; }

# ── Defaults ─────────────────────────────────────────────────────────────────
THEME_NAME="leenium"
THEME_SOURCE="$SCRIPT_DIR/theme"
DEST_DIR="/usr/share/plymouth/themes/$THEME_NAME"
DRY_RUN=false

# ── Usage ─────────────────────────────────────────────────────────────────────
usage() {
  cat <<EOF
Usage: sudo $0 [--dry-run] [--dest-dir <path>] [--help]

  --dry-run          Print what would be done without modifying the system.
  --dest-dir <path>  Install the theme to <path> instead of the default
                     $DEST_DIR
  --help             Show this message.
EOF
  exit 0
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --dest-dir) die "Missing value for --dest-dir (use: --dest-dir <path>)" ;;
    --dest-dir=*) DEST_DIR="${arg#--dest-dir=}" ;;
    --help|-h) usage ;;
    *) die "Unknown argument: $arg" ;;
  esac
done

$DRY_RUN && warn "Dry-run mode — no changes will be written."

# ── Preflight checks ──────────────────────────────────────────────────────────
[[ $EUID -eq 0 ]] || die "Run with sudo or as root"
[[ -d $THEME_SOURCE ]] || die "Theme source not found: $THEME_SOURCE"
[[ -f $THEME_SOURCE/$THEME_NAME.plymouth ]] || die "Missing theme descriptor: $THEME_SOURCE/$THEME_NAME.plymouth"

command -v plymouth      &>/dev/null || die "'plymouth' not found — is plymouth installed?"
command -v plymouthd     &>/dev/null || die "'plymouthd' not found — is plymouth installed?"
command -v plymouth-set-default-theme &>/dev/null || die "'plymouth-set-default-theme' not found"

# ── Distro / initramfs detection ──────────────────────────────────────────────
# Prefer the tool actually on PATH, fall back to the distro family.
DISTRO_ID="unknown"
if [[ -r /etc/os-release ]]; then
  DISTRO_ID=$(. /etc/os-release; echo "${ID:-unknown}")
fi

rebuild_cmd=""
rebuild_hint=""

if command -v update-initramfs &>/dev/null; then
  rebuild_cmd="update-initramfs -u"                    # Debian / Ubuntu
elif command -v mkinitcpio &>/dev/null; then
  rebuild_cmd="mkinitcpio -P"                          # Arch
elif command -v dracut &>/dev/null; then
  rebuild_cmd="dracut -f"                              # Fedora / RHEL
elif command -v mkinitrd &>/dev/null; then
  rebuild_cmd="mkinitrd"                               # openSUSE
else
  case "$DISTRO_ID" in
    debian|ubuntu) rebuild_hint="update-initramfs -u" ;;
    arch|manjaro|endeavouros) rebuild_hint="mkinitcpio -P" ;;
    fedora|rhel|centos) rebuild_hint="dracut -f" ;;
    opensuse*) rebuild_hint="mkinitrd" ;;
  esac
  warn "No supported initramfs tool detected — regenerate your initramfs manually (e.g. $rebuild_hint)."
fi

if [[ -z $rebuild_cmd && -z $rebuild_hint ]]; then
  warn "Could not determine the initramfs rebuild command — regenerate it manually."
fi

info "Detected distro: ${DISTRO_ID}"
[[ -n $rebuild_cmd ]] && info "Initramfs rebuild: $rebuild_cmd"

# ── 1. Deploy theme payload → $DEST_DIR ───────────────────────────────────────
info "Installing theme to ${C_ACCENT}$DEST_DIR${C_RST}"

if $DRY_RUN; then
  info "[dry-run] mkdir -p $DEST_DIR"
  info "[dry-run] cp $THEME_SOURCE/* → $DEST_DIR/"
else
  mkdir -p "$DEST_DIR"
  cp "$THEME_SOURCE"/"$THEME_NAME.plymouth" "$THEME_SOURCE"/"$THEME_NAME.script" "$THEME_SOURCE"/*.png "$DEST_DIR/"
fi

# Substitute the install path into the descriptor (required by the script module).
if $DRY_RUN; then
  info "[dry-run] write ImageDir/ScriptFile = $DEST_DIR into $DEST_DIR/$THEME_NAME.plymouth"
else
  sed -i \
    -e "s|@THEME_DIR@|$DEST_DIR|g" \
    "$DEST_DIR/$THEME_NAME.plymouth"
fi
ok "$DEST_DIR/$THEME_NAME.plymouth"

# ── 2. Set as the default theme ───────────────────────────────────────────────
if $DRY_RUN; then
  info "[dry-run] plymouth-set-default-theme $THEME_NAME"
else
  plymouth-set-default-theme "$THEME_NAME"
  ok "default theme set to $THEME_NAME"
fi

# ── 3. Regenerate initramfs ───────────────────────────────────────────────────
if [[ -n $rebuild_cmd ]]; then
  if $DRY_RUN; then
    info "[dry-run] $rebuild_cmd"
  else
    info "Running $rebuild_cmd..."
    eval "$rebuild_cmd"
  fi
elif [[ -n $rebuild_hint ]]; then
  warn "Skipped initramfs rebuild — run: $rebuild_hint"
fi

echo -e "\n${C_BRIGHT}Leenium Plymouth theme installed. Reboot to see it.${C_RST}"