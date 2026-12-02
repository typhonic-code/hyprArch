#!/usr/bin/env bash
# HyDE screenshot modes, using the local tools directly.
set -euo pipefail

mode=${1:-region}
geometry=()
picker_pid=
temporary=
cleanup() {
    if [[ -n $picker_pid ]]; then
        kill "$picker_pid" 2>/dev/null || true
        wait "$picker_pid" 2>/dev/null || true
    fi
    if [[ -n $temporary ]]; then rm -f -- "$temporary"; fi
}
trap cleanup EXIT

case $mode in
    region|annotate|freeze)
        if [[ $mode == freeze ]]; then
            hyprpicker -r -z &
            picker_pid=$!
            sleep 0.2
        fi
        region=$(slurp) || exit 0
        [[ -n $region ]] || exit 0
        geometry=(-g "$region")
        ;;
    output)
        output=$(hyprctl -j monitors | python3 -c 'import json, sys; print(next(m["name"] for m in json.load(sys.stdin) if m["focused"]))')
        geometry=(-o "$output")
        ;;
    all) ;;
    *) echo "Usage: screenshot.sh {region|all|output|freeze|annotate}" >&2; exit 2 ;;
esac

pictures=$(xdg-user-dir PICTURES)
directory=${pictures:-"$HOME/Pictures"}/Screenshots
mkdir -p -- "$directory"
temporary=$(mktemp --suffix=.png "$directory/.capture-XXXXXXXX")
grim "${geometry[@]}" "$temporary"
filename=${temporary##*/.capture-}
destination="$directory/$(date +%F_%H-%M-%S)-$filename"
if [[ $mode == annotate ]]; then
    satty --filename "$temporary" --output-filename "$destination" --copy-command wl-copy
else
    mv -- "$temporary" "$destination"
    wl-copy --type image/png < "$destination"
    notify-send -a Screenshot 'Screenshot saved and copied' "$destination"
fi
