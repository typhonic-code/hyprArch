#!/usr/bin/env bash
set -euo pipefail

usage() { echo 'Usage: setup-nvidia.sh [--with-remote]'; }
with_remote=false
case "${1-}" in
    --help|-h) usage; exit 0 ;;
    --with-remote) with_remote=true; shift ;;
esac
if (( $# )); then usage >&2; exit 2; fi
if (( EUID == 0 )); then
    echo 'Run this from your Hyprland account. The helper uses sudo when needed.' >&2
    exit 1
fi

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo=$(cd -- "$here/../../.." && pwd)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}/voxtype

mapfile -t packages < "$repo/packages/voxtype-aur.txt"
yay -S --needed "${packages[@]}"
mkdir -p -- "$config_dir"
if [[ ! -e $config_dir/config.toml && ! -L $config_dir/config.toml ]]; then
    cp --no-clobber -- "$repo/configs/voxtype/config.toml" "$config_dir/config.toml"
fi
sudo voxtype setup gpu --enable --backend vulkan
voxtype setup --download
systemctl --user enable voxtype.service
systemctl --user restart voxtype.service
touch -- "$config_dir/hyprland-enabled"

if [[ $with_remote == true ]]; then
    mapfile -t packages < "$repo/packages/voxtype-remote.txt"
    sudo pacman -S --needed "${packages[@]}"
    sudo python3 "$here/configure-remote.py" /etc/keyd "$repo/configs/voxtype/remote.conf"
    sudo systemctl enable --now keyd.service
    sudo keyd reload
fi
echo 'Run hyprctl reload inside Hyprland, then tap Super+D to start and stop dictation.'
