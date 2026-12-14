# Enable software cursors and prefer Terminator

From the updated checkout, run the helper as your desktop user:

```sh
./scripts/post-install/cursor-terminal/setup.sh
hyprctl reload
```

The helper enables Hyprland’s software cursor and installs Terminator and `xdg-terminal-exec`. It puts `terminator.desktop` first in `xdg-terminals.list` under your XDG config directory (usually `~/.config`). Existing entries are preserved, and the helper prints a backup path when it replaces an existing list.

Move the pointer across your displays and run `hyprctl getoption cursor:no_hardware_cursors` to verify the value is 1. Run `xdg-terminal-exec` to test the terminal preference. A desktop-specific terminal preference list can take priority over the generic list. The repo’s **Super+T** shortcut launches Kitty directly.

To revert, remove `hypr/software-cursor-enabled` from your XDG config directory and run `hyprctl reload`. Restore the saved terminal list, or remove the generated `xdg-terminals.list` if you had no previous preference.
