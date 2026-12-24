# hyprArch

A personal Hyprland desktop for Arch Linux. Start with a minimal Arch install, then use this checkout to install and configure the desktop.

**[Shortcut guide](docs/shortcuts.md)** · Press **Super+/** on the desktop or type `shortcuts` in Zsh. Try `shortcuts yazi` or `shortcuts history` to start with a search.

In virt-manager, choose **Virtio** video with **3D acceleration** and enable **OpenGL** on the display before installing Arch. GPU passthrough also provides accelerated graphics.

## Phase 0 — Install Arch

In `archinstall`, choose the **Minimal** profile, **NetworkManager** for networking, and **PipeWire** for audio. Create a regular user with sudo access. Enter these additional packages:

```text
git kitty nano base-devel ufw
```

After reboot, sign in at the console and run `nmcli device status`. Check that your network interface shows as connected. If you use SSH to access this machine, run `sudo ufw allow 22/tcp` before enabling the firewall. Substitute your configured TCP port if it differs and check that the command succeeds.

```sh
sudo ufw enable
sudo systemctl enable ufw.service
sudo ufw status
```

If connected over SSH, open a second SSH connection to verify access before closing the first.

## Phase 1 — Install the desktop and personal environment

From your regular user account:

```sh
mkdir -p ~/src
git clone https://github.com/typhonic-code/hyprArch.git ~/src/hyprArch
cd ~/src/hyprArch
./setup.sh
```

The default run has eight numbered blocks. Run `./setup.sh --help` to see the install options.

1. Upgrade Arch and install the desktop packages.
2. Link the Gruvbox Retro configuration, backing up existing files when needed.
3. Install the Gruvbox Retro greeter and enable SDDM for graphical login on the next boot.
4. Enable NetworkManager and the BlueZ Bluetooth service.
5. Install your personal applications and tools.
6. Set Zsh as your login shell.
7. Install KVM virtualization tools, enable libvirt, and start its default NAT network.
8. Install the packages in your AUR list.

With `--nvidia`, NVIDIA installation runs between KVM and AUR. If building `yay` or installing an AUR package fails, setup reports the error after the earlier stages have completed.

Edit the package lists to choose what each section installs.

| Package list | Contents |
| --- | --- |
| `packages/desktop.txt` | Hyprland, Waybar, and the packages used by the desktop config |
| `packages/environment.txt` | Personal applications and tools from the official Arch repositories, including `dig` and `nslookup` for DNS lookups |
| `packages/environment-aur.txt` | Visual Studio Code |
| `packages/kvm.txt` | QEMU desktop, libvirt, Virtual Machine Manager, guest firmware, TPM emulation, and networking tools |
| `packages/nvidia.txt` | `nvidia-open`, `nvidia-utils`, CUDA, cuDNN, the Ollama CUDA backend, and the NVIDIA Container Toolkit |

For a supported NVIDIA GPU running the standard Arch `linux` kernel, run `./setup.sh --nvidia` to install the open kernel modules, NVIDIA userspace utilities, and compute packages. Regular Ollama is part of the default environment.

After reboot, open **Virtual Machine Manager** and use its **QEMU/KVM** system connection. Setup adds your desktop account to the `libvirt` group so it can manage system VMs. Run `virsh -c qemu:///system net-list --all` to check that the `default` network is active with autostart enabled. Guests on this network use NAT for outbound access. When UFW is installed, setup allows IPv4 DHCP and DNS requests to the host on the default NAT bridge. It also allows IPv4 traffic arriving on that bridge to be forwarded to other networks. Run `sudo ufw status verbose` to see the bridge’s `ALLOW FWD` rule.

Run `sudo virt-host-validate qemu` to check host support. If this Arch installation is itself a VM, the outer hypervisor must expose hardware virtualization for KVM acceleration. [ArchWiki KVM](https://wiki.archlinux.org/title/KVM) · [ArchWiki libvirt](https://wiki.archlinux.org/title/Libvirt)

Setup installs Zsh and sets it as the login shell for the account running the script. Sign out and back in, open Kitty, and run `echo "$SHELL"` to verify it.

Setup selects Kitty for Rofi and XDG terminal requests. Run `xdg-terminal-exec` to check the default.

Kitty uses **FiraCode Nerd Font Mono** for both terminal text and prompt symbols. After setup, open a new Kitty window and run `fc-match 'FiraCode Nerd Font Mono'` to verify the font match.

The configuration step links the official **Gruvbox Rainbow** preset to `~/.config/starship.toml` (or `$XDG_CONFIG_HOME/starship.toml`) and backs up an existing file before replacing it. Setup installs Starship and enables it in interactive Zsh sessions that use the default prompt. Edit `configs/starship/starship.toml` to customize the colors or modules. [Gruvbox Rainbow preset](https://starship.rs/presets/gruvbox-rainbow)

If Starship is unavailable, the fallback Zsh prompt shows the last two parts of your current directory. Its prompt mark turns red when a command fails. Setup adds one source line to your interactive `.zshrc` and respects an existing custom prompt. A fresh shell gets tab completion and a persistent history of 10,000 entries.

Open a new Kitty window or run `exec zsh` to load the shortcuts. Try typing `echo one two` and pressing **Ctrl+Left** to move back to `two`.

| Zsh shortcut | Action |
| --- | --- |
| Ctrl+Left / Ctrl+Right | Move backward or forward by word |
| Ctrl+Backspace / Ctrl+Delete | Delete the previous or next word |
| Home / End | Jump to the beginning or end of the line |
| Up / Down | Search history by the text before the cursor, or browse all history on an empty line |
| Tab / Shift+Tab | Complete or cycle forward through matches, or cycle backward |
| Right arrow at the end of the line | Accept the autosuggestion |
| Ctrl+R | Search history with fzf |
| Ctrl+T | Select files or directories with fzf and insert their paths |
| Alt+C | Select a directory with fzf and enter it |

Zsh highlights commands as you type. Tab uses extra definitions from zsh-completions, tries case-insensitive matches if exact matching fails, and lets you navigate the menu with arrow keys. New history configurations share timestamped commands across sessions and suppress duplicates during search and saving. Avoid typing secrets into commands.

Zoxide learns directories as you visit them. After visiting the checkout, try `z hyprArch` from another directory or `zi` for an interactive picker. An existing `z` alias or function takes precedence.

On an older checkout with the Zsh config already linked, install the tools with `sudo pacman -Syu --needed zsh-autosuggestions zsh-syntax-highlighting zsh-completions fzf zoxide`, then open a new Kitty window.

Kitty sends Ctrl+Backspace as Ctrl+H, so both delete the previous word. Personal bindings in `.zshrc` after the setup source line take precedence.

Type **`y`** to browse folders in Yazi, or **`y ~/Downloads`** to start somewhere specific. Press **`q`** to return to Zsh in the folder you were browsing. Press **`Q`** to keep your original shell directory. Open a new Zsh terminal after setup to try it. [Yazi’s shell integration](https://yazi-rs.github.io/docs/quick-start/#shell-wrapper)

Use one package name per line. Blank lines and lines starting with `#` are ignored. The installer uses `--needed` to skip installed, up-to-date packages. An empty AUR list skips the AUR install entirely. With entries in the list, setup uses your existing `yay` or builds `yay-bin` with `makepkg -si` as your regular user. Respond to the package review and installation prompts. If setup stops, it prints the block name and the command to rerun after resolving the error.

The installer links desktop settings from `configs/` into `~/.config/` (or `$XDG_CONFIG_HOME`). If it replaces an existing file, it prints the backup location under `~/.local/state/hypr-arch-vm/` (or `$XDG_STATE_HOME/hypr-arch-vm/`). Keep the checkout in place so the links continue to work.

Reboot with `systemctl reboot`, choose **Hyprland** in SDDM, and sign in. Look for Waybar at the top of the screen. Press **Super+A** or **Super+Space** to open Rofi, type **Kitty**, and press Enter. To open Kitty directly, press **Super+T**. **Super+Q** or **Super+Shift+Q** closes the focused window and **Super+Delete** exits the session.

### Gruvbox Retro

The desktop uses HyDE’s Gruvbox Retro window borders, spacing, Waybar colors, Kitty palette, and nine wallpapers. Rofi uses the Gruvbox Retro colors, and Dunst uses the same palette for notifications. [Upstream theme and assets](https://github.com/HyDE-Project/hyde-themes/tree/a00ab7d183c877152c997fdac5d877a38dea30f1)

Setup installs HyDE’s bundled `Gruvbox-Plus-Dark` icons for GTK apps including Thunar. Rofi’s app launcher uses `Tela-circle-dracula` from the official Arch Extra package `tela-circle-icon-theme-dracula`.

Setup installs HyDE’s Capitaine Cursors (Gruvbox) in `/usr/share/icons/Gruvbox-Retro` and selects size 20 for GTK and Hyprland. Hyprland applies the cursor at login. To switch immediately after setup, run `hyprctl setcursor Gruvbox-Retro 20` in the running session. [Original cursor archive](https://github.com/HyDE-Project/hyde-themes/blob/a00ab7d183c877152c997fdac5d877a38dea30f1/Source/Cursor_Gruvbox.tar.gz)

The app launcher uses [HyDE’s Style 1 (Sideview)](https://github.com/HyDE-Project/HyDE/blob/cc824554ac63417d58253ea6764dc0045d963dce/Configs/.local/share/hyde/rofi/themes/style_1.rasi) with the bundled wall.jpg. The wallpaper picker and shortcut guide keep a searchable list.

Qt 6 widget apps such as Ark and Okular use qt6ct. Setup supplies Kvantum and a Gruvbox palette as defaults and respects saved qt6ct preferences.

Setup also installs HyDE’s GTK 3 and GTK 4 styles in your user data directory under the name `Gruvbox-Retro-hypr-arch-vm`. It selects that theme for GTK apps such as `pavucontrol` and sets the desktop color preference to `prefer-dark` for apps that provide their own dark palette. Close and reopen the mixer after running setup. To check the active preferences, run:

```sh
gsettings get org.gnome.desktop.interface gtk-theme
gsettings get org.gnome.desktop.interface color-scheme
```

The bundled archive comes from HyDE’s Gruvbox Retro theme. [Original GTK archive](https://github.com/HyDE-Project/hyde-themes/blob/a00ab7d183c877152c997fdac5d877a38dea30f1/Source/Gtk_GruvboxRetro.tar.gz)

Press **Super+Shift+W** to browse wallpaper previews in Rofi. Press **Enter** to apply your choice or **Esc** to cancel. The first session shows `wall.jpg`. Later sessions restore your last choice with `swaybg`.

### Notifications

Dunst uses the calendar’s olive background and pale green text for normal notifications. Critical alerts use cream text and a red-orange border. Setup links the theme into `dunst/dunstrc.d/` and creates a base `dunstrc` when missing so Dunst loads the theme.

After pulling a palette change, preview both urgency levels in your desktop session:

```sh
dunstctl reload
notify-send -u normal -t 5000 'Normal notification' 'Olive background, green border.'
notify-send -u critical -t 5000 'Critical notification' 'Olive background, red-orange border.'
```

### Login screen

SDDM uses **Corners**, the greeter bundled by HyDE. Its clock sits at the top right, the user and password fields at the bottom right, and the session and power menus at the bottom left. This copy uses Qt 6, Gruvbox Retro colors, and the theme’s Misty Forest wallpaper. The installer copies the greeter into `/usr/share/sddm/themes/gruvbox-retro/` so it is available before anyone signs in. [HyDE’s Corners source archive](https://github.com/HyDE-Project/HyDE/blob/cc824554ac63417d58253ea6764dc0045d963dce/Source/arcs/Sddm_Corners.tar.gz)

To preview the installed theme from a terminal inside your desktop, run:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/gruvbox-retro
```

The next graphical login uses the new theme. If a previous SDDM customization still appears, check the `[Theme]` section in `/etc/sddm.conf`, which takes precedence over the installer's `/etc/sddm.conf.d/90-hypr-arch-vm.conf`.

### Waybar and screen lock

The left side adapts [HyDE’s Hyprdots 11](https://github.com/HyDE-Project/HyDE/blob/cc824554ac63417d58253ea6764dc0045d963dce/Configs/.local/share/waybar/layouts/hyprdots/11.jsonc) and its [pill shapes and temperature colors](https://github.com/HyDE-Project/HyDE/tree/cc824554ac63417d58253ea6764dc0045d963dce/Configs/.local/share/waybar/styles). The first group shows CPU usage, memory in GiB, then CPU and GPU temperatures when available. Click memory to switch to a percentage. Temperatures refresh every five seconds using Linux hardware sensors, with an optional `nvidia-smi` fallback for the GPU. The second group shows each monitor’s own workspaces and expands the active one.

After updating an existing checkout, rerun `./setup.sh` to link the new temperature helper. Run `pkill -USR2 -x waybar` in Hyprland, hover over the temperatures to identify each sensor, and press **Super+2** to check the active workspace.

The center and right groups retain the Hyprdots 16 styling. The update indicator beside the clock checks for Arch repository updates hourly. It shows zero when packages are current. If the check fails, it shows a question mark and retries every minute until a check succeeds. Hover over the centered clock to see the current month with today highlighted. Scroll over the clock to browse the calendar, or right-click to switch between month and year views. The right group includes the tray, Bluetooth, incoming TCP activity, volume and power controls. Scroll over the speaker to adjust volume or click it to mute. The battery indicator depends on the hardware exposed to the session. [Upstream layout 16](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/share/waybar/layouts/hyprdots/16.jsonc)

The far-right power button follows HyDE layout 11 and opens the bundled Python/GTK menu, styled with HyDE’s [wlogout Style 1](https://github.com/HyDE-Project/HyDE/blob/cc824554ac63417d58253ea6764dc0045d963dce/Configs/.config/wlogout/style_1.css). Left-click to open the six session actions, then single-click a tile to run it. Right-click the power button for HyDE’s compact menu with a shutdown action and reboot options. Click the empty area around the tiles or press **Esc** to dismiss the overlay. Hibernate and reboot to UEFI depend on machine support.

Press **Super+L** or choose **Lock** from the Waybar power menu to lock the session immediately. Hypridle also requests a lock before suspend or hibernation. The supplied configuration has no inactivity timer. Hyprlock displays a blurred version of the selected wallpaper. Type your account password and press **Enter** to unlock.

### Window and workspace shortcuts

Press **Super+/** to search the [shortcut guide](docs/shortcuts.md) by tool, key or action. Rofi ignores case, so `yazi` and `Yazi` find the same shortcuts. The guide uses the launcher’s Gruvbox Retro palette and a wider list for descriptions. In Zsh, `shortcuts` opens the same list in fzf. Both guides are read-only. **Esc** closes them.

Both menus read `hyprctl -j binds` each time and add the application shortcuts from [shortcuts.tsv](configs/hypr/shortcuts.tsv). An asterisk marks an app default. Outside Hyprland the menus still show application entries. The Markdown guide includes the repo’s desktop defaults. After editing bindings or the table, regenerate it with `nvim --headless -u NONE -l scripts/shortcuts.lua`. The live lookup adapts HyDE’s shortcut hint. [HyDE shortcut helper](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/lib/hyde/keybinds/hint-hyprland.py)

Use **Super+Shift+E** to find a file in Rofi. **Super+Arrow** focuses a neighboring window. **Super+Shift+Arrow** resizes the focused window in 30-pixel steps. **Super+Ctrl+Shift+Arrow** moves a tiled window in that direction or nudges a floating window by 30 pixels.

| Shortcut | Action |
| --- | --- |
| **Super+B** | Open the default web browser |
| **Super+Tab** | List open windows in Rofi and focus the selected window |
| **Alt+F4** | Close the focused window |
| **Super+Alt+F4** | Force-kill the focused window |
| **Ctrl+Alt+Delete** | Open the Waybar logout menu |
| **Super+left/right mouse drag** | Move / resize the window |
| **Super+Ctrl+Left/Right** | Switch to the previous / next workspace |
| **Super+Ctrl+Alt+Left/Right** | Move the focused window to the previous / next workspace and follow it |
| **Super+wheel up/down** | Cycle backward / forward through occupied workspaces |

The workspace shortcuts below use the top number row. Keys **1–9** select workspaces 1–9, and **0** selects workspace 10.

| Shortcut | Action |
| --- | --- |
| **Super+number** | Switch to that workspace |
| **Super+Shift+number** | Move the focused window there and follow it |
| **Super+Alt+number** | Send the focused window there and stay on the current workspace |

Try **Super+T** to open Kitty, **Super+Shift+2** to take it to workspace 2, then **Super+1** to return. [HyDE’s upstream bindings](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/share/hypr/lua/key_binds.lua)

Use **Super+Shift+S** to move the focused window to the scratchpad and follow it. Use **Super+Alt+S** to send it there and stay on your current workspace. Press **Super+S** on any workspace to show or hide the scratchpad. [HyDE’s scratchpad bindings](https://github.com/HyDE-Project/HyDE/blob/cc824554ac63417d58253ea6764dc0045d963dce/Configs/.local/share/hypr/lua/key_binds.lua#L344-L350)

The eye beside the Waybar tray turns red for unread incoming TCP activity. It checks local listening ports every second and ignores loopback peers. Hover until the tooltip opens to see the endpoints and acknowledge the activity. The eye turns blue and stays blue for those connections. A new connection turns it red again. Closed connections still count as unread until you hover or restart Waybar. The tooltip lists all active connections separately and retains up to 100 recent records across unread and last acknowledged activity. It shows how many older records were omitted. Gray indicates the monitor is unavailable. Very brief connections can escape detection between checks.

### Displays and brightness

Open **Displays Settings** from Rofi or press **Super+Shift+D**. Arrange the outputs, choose resolution and scale, then apply and confirm the layout. Hyprland loads the machine’s `monitors.lua` and optional `workspaces.lua` from its user config directory. You can change the layout in the VM even when it exposes only one output.

On hardware with a backlight, use the brightness keys. Press **Super+Shift+D** to open display settings. Like HyDE, brightness uses five-point steps and finer steps near minimum. In a typical virt-manager guest, the host controls the physical backlight. [HyDE brightness helper](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/lib/hyde/brightnesscontrol.sh)

### Screenshots and colors

| Shortcut | Action |
| --- | --- |
| **Super+P** | Drag to capture a region |
| **Super+Ctrl+P** | Freeze the screen, then select a region |
| **Super+Alt+P** | Capture the focused monitor |
| **Print** | Capture all monitors |
| **Super+Shift+Print** | Select a region and open Satty to annotate, save, or copy it |
| **Super+Shift+P** | Pick a pixel and copy its hex color |

Regular captures save a PNG in the **Screenshots** folder under your Pictures directory and copy it to the clipboard. **Esc** cancels region selection. [HyDE screenshot workflow](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/lib/hyde/screenshot.sh)

### Audio and media

Right-click the Waybar speaker for **PulseAudio Volume Control** (`pavucontrol`) to route individual apps, choose outputs, and set microphone levels. Left-click toggles mute and scrolling adjusts volume. Following HyDE, **F10/F11/F12** mute, lower, and raise volume. The speaker and microphone keys also work. Playback keys control compatible media players through `playerctl`.

### Network, Bluetooth, and drives

Use the NetworkManager tray menu to join Wi-Fi or run `nm-connection-editor` to edit connections. Click the Bluetooth icon beside the Waybar tray to open **Bluetooth Manager** (Blueman) and pair devices. In virt-manager, pass a Bluetooth adapter through to the guest before pairing. Check `bluetoothctl list` for a visible controller.

**Super+E** opens Thunar. Press **F3** to toggle split view and browse a different folder in each pane. Thunar is the default for opening folders. Ark handles archives. When a removable drive is attached, udiskie shows a tray menu for mounting, opening, and safely removing it. It waits for you to choose **Mount**, following HyDE’s default. A USB drive attached to the host must be passed through to appear in the guest. [HyDE session applets](https://github.com/HyDE-Project/HyDE/blob/cc82455/Configs/.local/share/hypr/lua/variables.lua)

### SSH keys and desktop credentials

Setup enables the GCR SSH agent for Git and SSH, and the GNOME Keyring socket for applications that use the desktop Secret Service. After running setup, sign out of Hyprland and sign back in so apps opened from Rofi and Kitty share the agent.

To import an existing key, replace the backup paths below with your own. If you already have an `id_rsa` or `id_rsa.pub` in `~/.ssh`, choose a new basename for both destination files. Skip the second copy if your backup contains only the private key.

```sh
install -d -m 700 ~/.ssh
(umask 077; set -C; cat /path/to/backup/id_rsa > ~/.ssh/id_rsa)
(set -C; cat /path/to/backup/id_rsa.pub > ~/.ssh/id_rsa.pub)
```

In a new Zsh terminal, run `sa` to load whichever of `~/.ssh/id_rsa` and `~/.ssh/id_ed25519` exist. Enter each passphrase if prompted. For a different filename, run `ssh-add ~/.ssh/<key-name>` with your filename. Run `ssh-add -l` to see the loaded fingerprints.

Launch VS Code from Rofi and run `ssh-add -l` in its integrated terminal. It should show the same fingerprints as Kitty. In a repository with an SSH remote that accepts the key, run **Git: Fetch** from the Command Palette to check authentication.

Element signs in through Matrix. It manages its own session and encryption recovery. Other desktop apps, including VS Code extensions, can use the Secret Service for stored credentials. To check that the service works from your Hyprland session, round-trip a temporary entry:

```sh
printf '%s' 'keyring works' | secret-tool store --label='hyprArch keyring test' hyprarch-test desktop-login
secret-tool lookup hyprarch-test desktop-login
secret-tool clear hyprarch-test desktop-login
```

The lookup should print `keyring works`. If prompted to create or unlock a keyring, use **Passwords and Keys** (Seahorse) to inspect the **Login** keyring. For automatic unlock at password-based SDDM login, its password must match your login password and the SDDM PAM configuration must load `pam_gnome_keyring.so` for authentication and session startup. Check with `grep -n pam_gnome_keyring /etc/pam.d/sddm`. Autologin provides no login password to unlock the keyring.

#### Configure password storage for VS Code and Element after installation

**VS Code.** Open the Command Palette with `Ctrl+Shift+P` and run **Preferences: Configure Runtime Arguments**. This opens `~/.vscode/argv.json`. Add the following property inside the existing object, keeping any other settings and separating properties with commas.

```jsonc
{
    "password-store": "gnome-libsecret"
}
```

Fully quit and reopen VS Code to apply the setting. It also applies when you launch VS Code from Rofi.

**Element Desktop.** Fully quit Element, including its tray instance, then launch it with the Electron password-store switch. Use this command each time you want to launch Element with GNOME Keyring.

```bash
element-desktop --password-store=gnome-libsecret
```

To verify, sign in to Matrix, fully quit Element, then run the same command again and confirm you are still signed in. Keep your Matrix recovery key available for restoring encrypted message history.

### Update an existing checkout

```sh
cd ~/src/hyprArch
git pull --ff-only
./setup.sh
```

For changes to an already-linked Waybar config, run `pkill -USR2 -x waybar` in the desktop session. Sign out and back in to load the full updated desktop configuration. Edits to the linked files are edits to the checkout and can be committed there.

## Post-install tasks

- [Configure password storage for VS Code and Element](#configure-password-storage-for-vs-code-and-element-after-installation)
- [Enable clipboard sharing with an Arch VM](docs/post-install/vm-clipboard.md)
- [Enable Voxtype dictation on an NVIDIA laptop, with optional Bluetooth remote](docs/post-install/voxtype.md)
- [Load private environment variables in Zsh](docs/post-install/private-env.md)
- [Enable software cursors](docs/post-install/cursor-terminal.md)
