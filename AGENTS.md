# Project goal

Make the owner’s personal Arch Linux desktop reproducible from a minimal install. The target is a Hyprland session with a consistent Gruvbox Retro appearance, the owner’s everyday tools, and a working KVM/libvirt environment. The README describes the install and the desktop controls.

## Working in this repository

- Prefer the original upstream repository for each component. If you find something useful outside that repository, share the source and explain how it could fit into this desktop. Discuss it with the owner before integrating it.
- Edit desktop configuration in `configs/`. Setup links these files into the user’s XDG config directory. When adding a linked file, include it in the `configs` array in `setup.sh`.
- Keep package choices in the lists under `packages/`. NVIDIA compute support is opt-in through `./setup.sh --nvidia`.
- Preserve existing user settings and the installer’s backup behavior. Consider both a fresh installation and someone rerunning setup on an older checkout.
- Keep the README in sync with changes to installation, shortcuts, and other visible desktop behavior. Record the upstream source when adapting HyDE assets.
- Check installer edits with `bash -n setup.sh` and `./setup.sh --help`. For graphical changes, give the user a specific way to reload and test the affected component in Hyprland.
