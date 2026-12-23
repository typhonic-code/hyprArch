# Enable software cursors

From the updated checkout, run the helper as your desktop user:

```sh
./scripts/post-install/cursor-terminal/setup.sh
hyprctl reload
```

Move the pointer across your displays and run `hyprctl getoption cursor:no_hardware_cursors` to verify the value is 1.

To revert, remove `hypr/software-cursor-enabled` from your XDG config directory and run `hyprctl reload`.
