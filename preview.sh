#!/usr/bin/env bash
# Renders a static LEENIUM Plymouth splash mock (1920x1080) for the README.
# Mirrors the live theme geometry: logo centred, password entry + lock + bullets,
# and the "Arc Pulse" arc ticks on the ring behind the entry.
#
# Requires: ImageMagick (magick)
#
# Usage: ./preview.sh [output.png]   (default: assets/preview.png)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$SCRIPT_DIR/theme"
OUT="${1:-$SCRIPT_DIR/assets/preview.png}"

command -v magick &>/dev/null || { echo "error: ImageMagick (magick) not found" >&2; exit 1; }

W=1920
H=1080
BG="#0b1113"

logo="$THEME_DIR/unlock.png"
entry="$THEME_DIR/entry.png"
lock="$THEME_DIR/lock.png"
bullet="$THEME_DIR/bullet.png"
tick_p="$THEME_DIR/arc_tick_primary.png"
tick_s="$THEME_DIR/arc_tick_secondary.png"

entry_w=$(magick identify -format '%w' "$entry")
entry_h=$(magick identify -format '%h' "$entry")

# Match the theme script: logo width equals the password entry width, aspect preserved.
logo_orig_w=$(magick identify -format '%w' "$logo")
logo_orig_h=$(magick identify -format '%h' "$logo")
logo_w=$entry_w
logo_h=$(( logo_orig_h * logo_w / logo_orig_w ))

logo_x=$(( (W - logo_w) / 2 ))
logo_y=$(( (H - logo_h) / 2 ))
entry_x=$(( (W - entry_w) / 2 ))
entry_y=$(( logo_y + logo_h + 40 ))
lock_h=$(( entry_h * 80 / 100 ))
lock_w=$(( 84 * lock_h / 96 ))
lock_x=$(( entry_x - lock_w - 15 ))
lock_y=$(( entry_y + entry_h/2 - lock_h/2 ))

cx=$(( W / 2 ))
cy=$(( entry_y + entry_h/2 ))

# Arc Pulse ticks: angle(deg), image
ticks=(
  "-37.5 $tick_p"
  "-12.5 $tick_p"
  "12.5  $tick_p"
  "37.5  $tick_p"
  "112.5 $tick_s"
  "150.0 $tick_s"
  "187.5 $tick_s"
  "51.0  $tick_s"
  "69.0  $tick_s"
)

tick_args=()
for spec in "${ticks[@]}"; do
  read -r ang img <<< "$spec"
  xy=$(awk -v a="$ang" -v r=14 -v cx="$cx" -v cy="$cy" -v tw=10 -v th=3 \
    'BEGIN { pi=3.141592653589793; x=cx+cos(a*pi/180)*r-tw/2; y=cy+sin(a*pi/180)*r-th/2; printf "%d %d", x, y }')
  read -r tx ty <<< "$xy"
  tick_args+=("(" "$img" ")" "-geometry" "+${tx}+${ty}" "-composite")
done

bullet_args=()
for i in 0 1 2 3; do
  bx=$(( entry_x + 20 + i * 12 ))
  by=$(( entry_y + entry_h/2 - 3 ))
  bullet_args+=("(" "$bullet" "-resize" "7x7" ")" "-geometry" "+${bx}+${by}" "-composite")
done

magick -size ${W}x${H} "xc:$BG" \
  "(" "$logo" "-resize" "${logo_w}x${logo_h}" ")" -geometry "+${logo_x}+${logo_y}" -composite \
  "$entry" -geometry "+${entry_x}+${entry_y}" -composite \
  "(" "$lock" "-resize" "${lock_w}x${lock_h}" ")" -geometry "+${lock_x}+${lock_y}" -composite \
  "${tick_args[@]}" \
  "${bullet_args[@]}" \
  "$OUT"

echo "Wrote $OUT"