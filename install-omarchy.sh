#!/usr/bin/env bash
# Installs the Leenium Plymouth boot theme on Omarchy.
#
# Omarchy ships Plymouth with the stock "omarchy" theme as the default. This
# installer deploys the full LEENIUM theme (Arc Pulse spinner + logo), switches
# the default, and regenerates the initramfs the same way omarchy-plymouth-set
# does (limine-mkinitcpio when present, else mkinitcpio -P).
#
# Note: a later `omarchy plymouth set-by-theme <theme>` switches the default back
# to the stock recolored omarchy theme — re-run this installer to restore the
# full LEENIUM splash.
#
# Usage:
#   sudo ./install-omarchy.sh [--dry-run] [--help]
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
Usage: sudo $0 [--dry-run] [--help]

  --dry-run   Print what would be done without modifying the system.
  --help      Show this message.
EOF
  exit 0
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=true ;;
    --help|-h) usage ;;
    *) die "Unknown argument: $arg" ;;
  esac
done

$DRY_RUN && warn "Dry-run mode — no changes will be written."

# ── Preflight checks ──────────────────────────────────────────────────────────
[[ $EUID -eq 0 ]] || die "Run with sudo or as root"
[[ -d $THEME_SOURCE ]] || die "Theme source not found: $THEME_SOURCE"
[[ -f $THEME_SOURCE/$THEME_NAME.plymouth ]] || die "Missing theme descriptor: $THEME_SOURCE/$THEME_NAME.plymouth"

command -v plymouth &>/dev/null || die "'plymouth' not found — is plymouth installed?"
command -v plymouth-set-default-theme &>/dev/null || die "'plymouth-set-default-theme' not found"

# Omarchy-specific: rebuild through limine-mkinitcpio when present (matches
# omarchy-plymouth-set), otherwise fall back to mkinitcpio.
if command -v limine-mkinitcpio &>/dev/null; then
  rebuild_cmd="limine-mkinitcpio"
else
  command -v mkinitcpio &>/dev/null || die "'mkinitcpio' not found"
  rebuild_cmd="mkinitcpio -P"
fi
info "Initramfs rebuild: $rebuild_cmd"

# ── 1. Deploy theme payload → $DEST_DIR ───────────────────────────────────────
info "Installing theme to ${C_ACCENT}$DEST_DIR${C_RST}"

if $DRY_RUN; then
  info "[dry-run] mkdir -p $DEST_DIR"
  info "[dry-run] cp $THEME_SOURCE/* → $DEST_DIR/"
  info "[dry-run] write ImageDir/ScriptFile = $DEST_DIR into $DEST_DIR/$THEME_NAME.plymouth"
else
  mkdir -p "$DEST_DIR"
  cp "$THEME_SOURCE"/"$THEME_NAME.plymouth" "$THEME_SOURCE"/"$THEME_NAME.script" "$THEME_SOURCE"/*.png "$DEST_DIR/"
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
if $DRY_RUN; then
  info "[dry-run] $rebuild_cmd"
else
  info "Running $rebuild_cmd..."
  eval "$rebuild_cmd"
fi

echo -e "\n${C_BRIGHT}Leenium Plymouth theme installed. Reboot to see it.${C_RST}"