#!/usr/bin/env python3
"""Read-only Rofi adaptation of HyDE's hint-hyprland.py (GPL-3.0)."""
import argparse
import csv
import json
from pathlib import Path
import subprocess
import sys

# HyDE's display order for the modifier bits returned by hyprctl binds.
MODIFIERS = {64: "Super", 32: "Hyper", 16: "Meta", 8: "Alt", 4: "Ctrl", 2: "Caps Lock", 1: "Shift"}
KEY_NAMES = {"slash": "/", "mouse:272": "Left drag", "mouse:273": "Right drag",
             "mouse_up": "Wheel up", "mouse_down": "Wheel down"}

# Inherit the Gruvbox Retro palette and font from rofi/config.rasi.
GUIDE_LAYOUT = """
window { width: 72%; }
listview { lines: 10; }
element { children: [element-text]; }
entry { placeholder: "Search tool, key or action"; }
@media (max-width: 1400px) { window { width: 94%; } }
@media (max-height: 750px) { listview { lines: 7; } }
"""


def live_shortcuts():
    try:
        result = subprocess.run(["hyprctl", "-j", "binds"], capture_output=True,
                                check=True, timeout=2, text=True)
        binds = json.loads(result.stdout)
        if not isinstance(binds, list):
            return []
    except (OSError, subprocess.SubprocessError, ValueError):
        return []

    rows = []
    for bind in binds:
        keys = [name for bit, name in MODIFIERS.items() if bind["modmask"] & bit]
        key = bind.get("key") or f'keycode {bind["keycode"]}'
        keys.append(KEY_NAMES.get(key, key))
        action = bind.get("description") or bind["dispatcher"]
        rows.append(("Hyprland", "+".join(keys), action, "Live"))
    return rows


def application_shortcuts():
    # Follow the setup symlink so older installations can use the updated checkout.
    path = Path(__file__).resolve().with_name("shortcuts.tsv")
    with path.open(encoding="utf-8") as stream:
        reader = csv.reader(stream, delimiter="\t", quoting=csv.QUOTE_NONE)
        next(reader)
        return list(reader)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--terminal", action="store_true", help="Browse in fzf")
    parser.add_argument("query", nargs="*")
    args = parser.parse_args()
    query = " ".join(args.query)
    rows = live_shortcuts()
    prompt = "Shortcuts" if rows else "App shortcuts"
    rows.extend(application_shortcuts())
    lines = []
    for tool, keys, action, source in rows:
        label = tool + ("*" if source == "Default" else "")
        lines.append(f"{label:<9}  {keys:<25}  {action}")
    legend = "* App default    ·    Esc to close"
    if args.terminal:
        command = ["fzf", "--layout=reverse", "--prompt", prompt + " > ",
                   "--header", legend, "--query", query]
    else:
        command = ["rofi", "-dmenu", "-i", "-no-custom", "-p", prompt, "-mesg", legend,
                   "-filter", query, "-theme-str", GUIDE_LAYOUT]
    try:
        result = subprocess.run(command, input="\n".join(lines) + "\n", text=True,
                                stdout=subprocess.DEVNULL)
    except OSError as error:
        sys.exit(str(error))
    # Neither interface executes the highlighted action. Esc is a normal exit.
    if result.returncode not in ((0, 1, 130) if args.terminal else (0, 1)):
        sys.exit(result.returncode)


if __name__ == "__main__":
    main()
