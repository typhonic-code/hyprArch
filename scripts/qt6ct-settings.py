#!/usr/bin/python3
"""Seed or report qt6ct's Appearance settings using its native INI format."""
import argparse
from pathlib import Path

from PyQt6.QtCore import QSettings

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("mode", choices=("defaults", "report"))
parser.add_argument("config_dir", type=Path)
args = parser.parse_args()
directory = args.config_dir.absolute() / "qt6ct"
settings = QSettings(str(directory / "qt6ct.conf"), QSettings.Format.IniFormat)
settings.beginGroup("Appearance")
defaults = {
    "style": "kvantum",
    "color_scheme_path": str(directory / "colors/gruvbox-retro.conf"),
    "custom_palette": True,
    "icon_theme": "Gruvbox-Plus-Dark",
}
# Read before writing so an actual Qt format error leaves the file untouched.
keys = settings.childKeys()
if settings.status() != QSettings.Status.NoError:
    raise SystemExit(f"Qt could not read {settings.fileName()}: {settings.status().name}")
for key, default in defaults.items():
    if args.mode == "report":
        print(f"INFO   qt6ct {key} = {settings.value(key, '<unset>')}")
    elif key not in keys:
        settings.setValue(key, default)
if args.mode == "defaults":
    settings.sync()
    if settings.status() != QSettings.Status.NoError:
        raise SystemExit(f"Qt could not save {settings.fileName()}: {settings.status().name}")
