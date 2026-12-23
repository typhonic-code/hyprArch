#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
    echo 'Run this as your desktop user.' >&2
    exit 1
fi
config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
mkdir -p -- "$config_dir/hypr"
touch -- "$config_dir/hypr/software-cursor-enabled"
echo 'Run hyprctl reload, then check hyprctl getoption cursor:no_hardware_cursors.'
