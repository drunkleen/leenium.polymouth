#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case ${1:-} in
  --help) echo "Usage: $0 [--dry-run|--uninstall]"; exit ;;
  --uninstall)
    (( EUID == 0 )) || { echo "Run uninstall with sudo." >&2; exit 1; }
    rm -f /etc/mkinitcpio.conf.d/zz-leenium.conf /etc/initcpio/install/leenium-splash \
      /etc/initcpio/leenium/{leenium.png,LeeniumSpinner.qml}
    omarchy-update-boot-splash
    exit ;;
  --dry-run|'') ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

hooks=$(bash -c 'source <(cat /etc/mkinitcpio.conf /etc/mkinitcpio.conf.d/*.conf); echo " ${HOOKS[*]} "')
if [[ $hooks != *" omarchy-splash "* ]]; then
  echo "No active omarchy-splash hook. For classic Plymouth use ./install.sh." >&2
  exit 1
fi
command -v omarchy-update-boot-splash >/dev/null
# Exercise the same transformation against the installed UI before installing.
BUILDROOT=$(mktemp -d)
trap 'rm -rf -- "$BUILDROOT"' EXIT
ui=$BUILDROOT/usr/lib/omarchy-splash/ui
mkdir -p "$ui"
cp /usr/share/omarchy/default/splash/ui/Splash.qml "$ui/"
cp theme/unlock.png "$BUILDROOT/leenium.png"
cp omarchy/LeeniumSpinner.qml "$BUILDROOT/"
source omarchy/leenium-splash
warning() { echo "$*" >&2; }
leenium_render "$ui" "$BUILDROOT"
grep -q 'LeeniumSpinner {' "$ui/Splash.qml"
echo "Verified Omarchy splash layout. Installation adds a mkinitcpio hook and rebuilds boot images."
[[ ${1:-} != --dry-run ]] || exit 0
(( EUID == 0 )) || { echo "Run install with sudo." >&2; exit 1; }
install -Dm644 theme/unlock.png /etc/initcpio/leenium/leenium.png
install -m644 omarchy/LeeniumSpinner.qml /etc/initcpio/leenium/
install -Dm644 omarchy/leenium-splash /etc/initcpio/install/leenium-splash
install -Dm644 omarchy/zz-leenium.conf /etc/mkinitcpio.conf.d/zz-leenium.conf
omarchy-update-boot-splash
