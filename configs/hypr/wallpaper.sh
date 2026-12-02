#!/usr/bin/env bash
set -euo pipefail

wallpapers=$(dirname -- "$(realpath -- "${BASH_SOURCE[0]}")")/wallpapers
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/hypr-arch-vm
selection=$state_dir/wallpaper

case ${1:-} in
    show|lock)
        name=wall.jpg
        if [[ -r $selection ]]; then
            IFS= read -r saved < "$selection" || saved=''
            if [[ $saved != */* && -f $wallpapers/$saved ]]; then
                name=$saved
            fi
        fi
        if [[ $1 == lock ]]; then
            export GRUVBOX_LOCK_WALLPAPER="$wallpapers/$name"
            exec hyprlock
        fi
        exec swaybg -m fill -i "$wallpapers/$name"
        ;;
    pick)
        images=("$wallpapers"/*.{jpg,png})
        choice=$(
            for image in "${images[@]}"; do
                label=${image##*/}
                printf '%s\0icon\x1f%s\n' "${label%.*}" "$image"
            done | rofi -dmenu -no-custom -format i -p 'Choose wallpaper' \
                -theme-str 'element-icon { size: 64px; }'
        ) || exit 0
        for i in "${!images[@]}"; do
            if [[ $choice == "$i" ]]; then
                mkdir -p -- "$state_dir"
                temp=$(mktemp "$state_dir/wallpaper.XXXXXXXX")
                printf '%s\n' "${images[i]##*/}" > "$temp"
                mv -fT -- "$temp" "$selection"
                systemctl --user restart hypr-arch-wallpaper.service
                exit
            fi
        done
        ;;
    *) echo 'Usage: wallpaper.sh {show|pick|lock}' >&2; exit 2 ;;
esac
