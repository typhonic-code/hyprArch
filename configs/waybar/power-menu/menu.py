#!/usr/bin/python3
"""Waybar session menu using HyDE's Style 1 tiles on a Wayland overlay."""
import os
from pathlib import Path
from string import Template

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gdk, Gtk, GtkLayerShell


def main():
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    actions = [
        ("lock", "Lock", "l", [str(config / "hypr/wallpaper.sh"), "lock"]),
        ("logout", "Logout", "e", ["hyprctl", "dispatch", "hl.dsp.exit()"]),
        ("suspend", "Suspend", "u", ["systemctl", "suspend"]),
        ("shutdown", "Shutdown", "s", ["systemctl", "poweroff"]),
        ("hibernate", "Hibernate", "h", ["systemctl", "hibernate"]),
        ("reboot", "Reboot", "r", ["systemctl", "reboot"]),
    ]
    display = Gdk.Display.get_default()
    pointer = display.get_default_seat().get_pointer()
    _, x, y = pointer.get_position()
    monitor = display.get_monitor_at_point(x, y)
    geometry = monitor.get_geometry()
    logical_height = geometry.height
    height = logical_height * monitor.get_scale_factor()
    rounding = 3  # Matches decoration.rounding in hyprland.lua.
    assets = Path(__file__).resolve().parent
    css = Template((assets / "style.css").read_text()).substitute(
        icon_dir=(assets / "icons").as_uri(), fntSize=max(1, min(height // 50, geometry.width // 64)),
        mgn=int(logical_height * .28), hvr=int(logical_height * .23),
        active_rad=rounding * 5, button_rad=rounding * 8,
    )
    provider = Gtk.CssProvider()
    provider.load_from_data(css.encode())
    window = Gtk.Window()
    screen = window.get_screen()
    window.set_visual(screen.get_rgba_visual())
    Gtk.StyleContext.add_provider_for_screen(screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
    GtkLayerShell.init_for_window(window)
    GtkLayerShell.set_monitor(window, monitor)
    GtkLayerShell.set_namespace(window, "waybar-power-menu")
    GtkLayerShell.set_layer(window, GtkLayerShell.Layer.OVERLAY)
    GtkLayerShell.set_keyboard_mode(window, GtkLayerShell.KeyboardMode.EXCLUSIVE)
    GtkLayerShell.set_exclusive_zone(window, -1)
    for edge in (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.BOTTOM,
                 GtkLayerShell.Edge.LEFT, GtkLayerShell.Edge.RIGHT):
        GtkLayerShell.set_anchor(window, edge, True)

    selected = None

    def choose(button, command):
        nonlocal selected
        selected = command
        window.destroy()

    shortcuts = {}
    row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, homogeneous=True)
    # Give the whole strip an inset so the edge tiles have the same usable width.
    inset = min(int(logical_height * .28), geometry.width // 12)
    row.set_margin_start(inset)
    row.set_margin_end(inset)
    for name, label, key, command in actions:
        button = Gtk.Button(label=label)
        button.set_name(name)
        button.get_child().set_yalign(.9)
        button.connect("clicked", choose, command)
        row.pack_start(button, True, True, 0)
        shortcuts[key] = button

    def key_press(widget, event):
        key = Gdk.keyval_name(event.keyval)
        if key == "Escape":
            widget.destroy()
        elif key in shortcuts:
            shortcuts[key].clicked()
        else:
            return False
        return True

    def background_press(widget, event):
        target = Gtk.get_event_widget(event)
        if event.button != Gdk.BUTTON_PRIMARY or (
            target is not None and target.get_ancestor(Gtk.Button) is not None
        ):
            return False
        widget.destroy()
        return True

    window.add_events(Gdk.EventMask.BUTTON_PRESS_MASK)
    window.connect("button-press-event", background_press)
    window.connect("key-press-event", key_press)
    window.connect("destroy", lambda *_: Gtk.main_quit())
    window.add(row)
    window.show_all()
    Gtk.main()
    if selected:
        os.execvp(selected[0], selected)


if __name__ == "__main__":
    main()
