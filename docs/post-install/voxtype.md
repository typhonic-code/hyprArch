# Voxtype dictation on an NVIDIA laptop

After the desktop setup, run the helper as your desktop user from the checkout root. It expects a working NVIDIA Vulkan driver and uses the AUR helper installed by setup.

```sh
./scripts/post-install/voxtype/setup-nvidia.sh
hyprctl reload
```

To include the two-button Bluetooth remote, run the same helper with `--with-remote`. You can add it later. Pair the remote in **Bluetooth Manager**. The helper enables keyd and maps device `248a:8266` volume-up to Super+D and volume-down to Enter. It backs up an existing dedicated profile before changing its mappings. If the remote shares an explicit profile with another device, separate their IDs before rerunning.

The helper installs the prebuilt Voxtype package, selects Vulkan, downloads the configured Whisper model, and starts the packaged user service at login. The supplied defaults reproduce the Voxtype 1.3.2 setup: local English transcription with `large-v3-turbo`, automatic GPU selection, the default microphone, and typed output with clipboard fallback. Existing Voxtype config is preserved. For an existing config, check that `[hotkey] enabled = false` when using the Hyprland shortcut. Use `voxtype setup model` to select another model. [Upstream installation guide](https://github.com/peteonrails/voxtype/blob/main/docs/INSTALL.md)

## Test in Hyprland

Focus a graphical text editor. Tap **Super+D**, release both keys, speak, and tap **Super+D** again. The transcript should appear once with a completion notification. Repeat with the remote’s volume-up button, then press its volume-down button to insert a newline. **Super+Shift+D** opens Display Settings. Check the laptop’s own volume keys still adjust audio.

Use `voxtype setup gpu` to confirm Vulkan, `systemctl --user is-active voxtype.service` for the daemon, and `voxtype info devices` to check microphone selection. View service logs with `journalctl --user -u voxtype.service -b`. Press **Super+/** and search for “Toggle voice dictation” to verify the binding loaded.

## Disable

Run `systemctl --user disable --now voxtype.service`, remove `${XDG_CONFIG_HOME:-$HOME/.config}/voxtype/hyprland-enabled`, and run `hyprctl reload`. For the remote, restore the saved keyd profile (the helper prints its backup path), or remove the newly created `/etc/keyd/voxtype-remote.conf`, then run `sudo keyd reload`.
