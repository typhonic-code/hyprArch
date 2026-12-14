#!/usr/bin/env bash
# Waybar reads one line per result from this continuous custom module.
while true; do
    updates=$(flock "$XDG_RUNTIME_DIR/waybar-checkupdates.lock" checkupdates)
    case $? in
        0) printf '%s\n' "$updates" | wc -l ;;
        2) echo 0 ;; # checkupdates found no available updates
        *)
            echo '?'
            sleep 60
            continue
            ;;
    esac
    sleep 3600
done
