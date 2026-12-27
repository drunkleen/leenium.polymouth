#!/usr/bin/env bash
# Run from a checkout or pipe the raw file to bash.
set -euo pipefail

die() { echo "Leenium: $*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
run() {
  if (( dry )); then
    printf '[dry-run] %q ' "$1"
    if (( $# > 1 )); then printf '%q ' "${@:2}"; fi
    printf '\n'
  else
    "$@"
  fi
}

download() (
  { have curl && have tar; } || die "Install curl and tar first."
  tmp=$(mktemp -d)
  trap 'rm -rf -- "$tmp"' EXIT
  echo "Downloading Leenium from GitHub..."
  curl -fsSL --retry 3 --proto '=https' \
    https://codeload.github.com/drunkleen/leenium.polymouth/tar.gz/refs/heads/master \
    -o "$tmp/source.tar.gz"
  mkdir "$tmp/src"
  tar -xzf "$tmp/source.tar.gz" --strip-components=1 -C "$tmp/src"
  [[ -f $tmp/src/omarchy/LeeniumSpinner.qml ]] || die "Incomplete or outdated archive."
  bash "$tmp/src/install.sh" "$@"
)

install_plymouth() {
  local file descriptor=$dest/leenium.plymouth
  local -a rebuild
  for file in leenium.plymouth leenium.script unlock.png spinner.png lock.png entry.png bullet.png; do
    [[ -s theme/$file ]] || die "Missing theme/$file"
  done
  { have plymouth && have plymouthd; } || die "Install and enable Plymouth before installing this theme."
  compgen -G '/usr/lib*/plymouth/script.so' >/dev/null ||
    compgen -G '/usr/lib/*/plymouth/script.so' >/dev/null ||
    die "Plymouth's script plugin is missing. On Ubuntu/Debian install plymouth-themes."
  if have update-initramfs; then
    rebuild=(update-initramfs -u -k all)
  elif have mkinitcpio; then
    rebuild=(mkinitcpio -P)
  elif have dracut; then
    rebuild=(dracut --regenerate-all --force)
  elif have mkinitrd; then
    rebuild=(mkinitrd)
  else
    die "No supported initramfs builder found."
  fi

  local alternatives=0
  if have update-alternatives && { update-alternatives --query default.plymouth >/dev/null 2>&1 ||
      ! have plymouth-set-default-theme; }; then
    alternatives=1
  elif ! have plymouth-set-default-theme; then
    die "No supported Plymouth theme selector found."
  elif [[ $dest != /usr/share/plymouth/themes/leenium ]]; then
    die "plymouth-set-default-theme requires the standard Leenium directory."
  fi

  echo "Installing classic Plymouth theme in $dest"
  run install -d -m755 "$dest"
  run install -m644 theme/*.png theme/leenium.script "$dest/"
  if (( dry )); then
    echo "[dry-run] Generate $descriptor"
  else
    sed "s|@THEME_DIR@|$dest|g" theme/leenium.plymouth > "$descriptor"
    chmod 644 "$descriptor"
  fi
  if (( alternatives )); then
    run update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth "$descriptor" 100
    run update-alternatives --set default.plymouth "$descriptor"
  else
    run plymouth-set-default-theme leenium
  fi
  run "${rebuild[@]}"
}

main() {
  local dry=0 dest=/usr/share/plymouth/themes/leenium hooks script=${BASH_SOURCE[0]:-}
  local -a args=("$@")
  while (( $# )); do
    case $1 in
      --dry-run) dry=1 ;;
      --dest-dir) shift; dest=${1:-} ;;
      --dest-dir=*) dest=${1#*=} ;;
      -h|--help) echo "Usage: install.sh [--dry-run] [--dest-dir /path/to/leenium]"; return ;;
      *) die "Unknown option: $1" ;;
    esac
    shift
  done
  [[ $dest =~ ^/[a-zA-Z0-9_./+-]+/leenium$ ]] || die "Expected an absolute theme path ending in /leenium."
  if [[ -z $script || ! -f $script ]]; then
    download "${args[@]}"
    return
  fi
  cd "$(dirname -- "$script")"
  if (( !dry && EUID != 0 )); then
    have sudo || die "Install sudo or run as root."
    exec sudo -- bash "$PWD/$(basename -- "$script")" "${args[@]}"
  fi
  PATH=$PATH:/usr/sbin:/sbin:/usr/share/omarchy/bin
  if [[ -f /etc/initcpio/install/omarchy-splash ]]; then
    hooks=$(bash -c 'source <(cat /etc/mkinitcpio.conf /etc/mkinitcpio.conf.d/*.conf); echo " ${HOOKS[*]} "')
    if [[ $hooks == *" omarchy-splash "* ]]; then
      [[ $dest == /usr/share/plymouth/themes/leenium ]] || die "--dest-dir applies only to classic Plymouth."
      echo "Detected Omarchy QuickShell splash."
      if (( dry )); then bash ./install-omarchy.sh --dry-run; else bash ./install-omarchy.sh; fi
      return
    fi
  fi
  install_plymouth
  if (( !dry )); then echo "Leenium installed. Reboot to see the splash."; fi
}

main "$@"
