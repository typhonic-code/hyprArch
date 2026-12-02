#!/usr/bin/env bash
# Adapted from HyDE's brightnesscontrol.sh. Use finer steps near minimum.
set -euo pipefail

if ! info=$(brightnessctl --class=backlight --machine-readable info 2>/dev/null); then
    exit 0  # A VM or external display may have no backlight device.
fi
IFS=, read -r device _ _ percent _ <<< "$info"
level=${percent%\%}
step=5
case ${1:-} in
    up)
        (( level < 10 )) && step=1
        brightnessctl --device="$device" set "+$step%" >/dev/null
        ;;
    down)
        (( level <= 10 )) && step=1
        if (( level <= 1 )); then
            brightnessctl --device="$device" set 1% >/dev/null
        else
            brightnessctl --device="$device" set "$step%-" >/dev/null
        fi
        ;;
    *) exit 2 ;;
esac
