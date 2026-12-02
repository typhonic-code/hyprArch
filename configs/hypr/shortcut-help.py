#!/usr/bin/env python3
"""Read-only Rofi adaptation of HyDE's hint-hyprland.py (GPL-3.0)."""
import json
import subprocess

# HyDE's display order for the modifier bits returned by hyprctl binds.
MODIFIERS = {64: "Super", 32: "Hyper", 16: "Meta", 8: "Alt", 4: "Ctrl", 2: "Caps Lock", 1: "Shift"}


def shortcut_row(bind):
    keys = [name for bit, name in MODIFIERS.items() if bind["modmask"] & bit]
    key = bind["key"] or f'keycode {bind["keycode"]}'
    keys.append("/" if key == "slash" else key)
    action = bind.get("description") or bind["dispatcher"]
    return f'{" + ".join(keys)}    {action}'


if __name__ == "__main__":
    binds = json.loads(subprocess.check_output(["hyprctl", "-j", "binds"], text=True))
    rows = [shortcut_row(bind) for bind in binds]
    subprocess.run(["rofi", "-dmenu", "-p", "Keyboard shortcuts"],
                   input="\n".join(rows), text=True, stdout=subprocess.DEVNULL)
