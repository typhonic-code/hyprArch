#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo 'Run this as your desktop user. The package install uses sudo.' >&2
    exit 1
fi
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.." && pwd)
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
prefs=$config_dir/xdg-terminals.list

mapfile -t packages < "$repo/packages/cursor-terminal.txt"
sudo pacman -S --needed "${packages[@]}"
mkdir -p -- "$config_dir/hypr"

if [[ -L $prefs && ! -f $prefs || -e $prefs && ! -f $prefs ]]; then
    echo "Expected a terminal preference file at $prefs" >&2
    exit 1
fi

# Put Terminator first and retain any other entries, comments, and directives.
tmp=$(mktemp -- "$config_dir/.xdg-terminals.list.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
echo 'terminator.desktop' > "$tmp"
if [[ -f $prefs ]]; then
    awk '$0 != "terminator.desktop"' "$prefs" >> "$tmp"
fi
if [[ ! -f $prefs ]] || ! cmp -s -- "$prefs" "$tmp"; then
    if [[ -f $prefs ]]; then
        backup=$(mktemp -d -- "$config_dir/xdg-terminals-backup.XXXXXXXX")
        cp -a -- "$prefs" "$backup/"
        echo "Saved existing preference to $backup/xdg-terminals.list"
    fi
    mv -T -- "$tmp" "$prefs"
fi
touch -- "$config_dir/hypr/software-cursor-enabled"
echo 'Run hyprctl reload in Hyprland, then run xdg-terminal-exec to test Terminator.'
