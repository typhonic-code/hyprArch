#!/usr/bin/env bash
set -euo pipefail

with_nvidia=false
if (( $# == 1 )) && [[ $1 == --help || $1 == -h ]]; then
    printf '%s\n' 'Usage: ./setup.sh [--nvidia]' \
        'Installs the Hyprland desktop, personal environment, and KVM virtualization tools.' \
        '  --nvidia  Also install nvidia-open, nvidia-utils, CUDA, cuDNN, the Ollama CUDA backend, and the NVIDIA Container Toolkit.'
    exit 0
elif (( $# == 1 )) && [[ $1 == --nvidia ]]; then
    with_nvidia=true
elif (( $# )); then
    echo "Usage: ./setup.sh [--nvidia]" >&2
    exit 2
fi

if (( EUID == 0 )); then
    echo "Run ./setup.sh as your regular desktop user. It uses sudo when needed." >&2
    exit 1
fi

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}
state_dir=${XDG_STATE_HOME:-"$HOME/.local/state"}/hypr-arch-vm
backup_dir=
step_number=0
current_step="Starting setup"
retry_command="./setup.sh"
step_count=8
if [[ $with_nvidia == true ]]; then
    step_count=9
    retry_command+=" --nvidia"
fi

report_exit() {
    local status=$?
    if (( status != 0 )); then
        printf '\nSetup stopped during "%s" (exit %d). Check the error above, then rerun %s.\n' \
            "$current_step" "$status" "$retry_command" >&2
    fi
}
trap report_exit EXIT

step() {
    local heading=$1 detail=$2 color='' reset=''
    current_step=$heading
    step_number=$((step_number + 1))
    if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
        color=$'\e[1;36m'
        reset=$'\e[0m'
    fi
    printf '\n%s[%d/%d] %s%s\n  %s\n' "$color" "$step_number" "$step_count" "$heading" "$reset" "$detail"
    if [[ -t 1 ]]; then
        sleep 0.7
    fi
}

install_list() {
    local list=$1 package
    local -a packages=()
    shift
    while read -r package || [[ -n $package ]]; do
        [[ -z $package || $package == \#* ]] && continue
        packages+=("$package")
    done < "$repo_dir/$list"
    if (( ${#packages[@]} == 0 )); then
        printf '  %s is empty. Skipping this package group.\n' "$list"
        return
    fi
    printf '  %s lists %d packages.\n' "$list" "${#packages[@]}"
    if [[ $1 == yay ]] && ! command -v yay >/dev/null; then
        echo "  Building yay-bin from the AUR with makepkg."
        bootstrap_yay
    fi
    "$@" --needed "${packages[@]}"
}

bootstrap_yay() (
    local build_dir
    build_dir=$(mktemp -d)
    trap 'rm -rf -- "$build_dir"' EXIT
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$build_dir/yay-bin"
    cd -- "$build_dir/yay-bin"
    makepkg -si
)

step "Desktop packages" "Upgrading Arch and installing the desktop packages with pacman."
install_list packages/desktop.txt sudo pacman -Syu

step "Desktop configuration" "Applying the Gruvbox Retro desktop settings in $config_dir."
(
    build_dir=$(mktemp -d)
    trap 'rm -rf -- "$build_dir"' EXIT
    cc -O2 -shared -fPIC "$repo_dir/configs/waybar/incoming-eye.c" \
        -o "$build_dir/incoming-eye.so" $(pkg-config --cflags --libs gtk+-3.0)
    sudo install -Dm755 "$build_dir/incoming-eye.so" /usr/local/lib/hyprarch/waybar-incoming-eye.so
)
configs=(
    hypr/hyprland.lua
    hypr/hyprlock.conf
    hypr/hypridle.conf
    hypr/wallpaper.sh
    hypr/brightness.sh
    hypr/screenshot.sh
    hypr/shortcut-help.py
    hypr/shortcuts.tsv
    systemd/user/hypr-arch-wallpaper.service
    waybar/config.jsonc
    waybar/temperature.py
    waybar/check-updates.sh
    waybar/incoming-sessions.py
    waybar/power.xml
    waybar/power-menu/menu.py
    waybar/style.css
    kitty/kitty.conf
    xdg-terminals.list
    Kvantum/GruvboxRetro/GruvboxRetro.kvconfig
    Kvantum/GruvboxRetro/GruvboxRetro.svg
    Kvantum/kvantum.kvconfig
    qt6ct/colors/gruvbox-retro.conf
    rofi/launcher-wall.jpg
    rofi/launcher.rasi
    rofi/theme.rasi
    waybar/power-menu/icons/{lock,logout,suspend,shutdown,hibernate,reboot}.png
    waybar/power-menu/style.css
    rofi/config.rasi
    dunst/dunstrc.d/50-gruvbox-retro.conf
    zsh/interactive.zsh
    starship/starship.toml
)
for relative in "${configs[@]}"; do
    if [[ ! -f $repo_dir/configs/$relative ]]; then
        echo "Missing config in checkout: $repo_dir/configs/$relative" >&2
        exit 1
    fi
done
linked=0
for relative in "${configs[@]}"; do
    source_file=$repo_dir/configs/$relative
    # Starship looks directly under XDG_CONFIG_HOME for its preset.
    if [[ $relative == starship/starship.toml ]]; then
        relative=starship.toml
    fi
    target=$config_dir/$relative
    mkdir -p -- "$(dirname -- "$target")"
    if [[ $source_file -ef $target ]]; then
        continue
    fi
    if [[ -d $target ]]; then
        echo "Expected a config file at $target, found a directory." >&2
        exit 1
    fi
    if [[ -e $target || -L $target ]]; then
        if [[ -z $backup_dir ]]; then
            mkdir -p -- "$state_dir"
            backup_dir=$(mktemp -d "$state_dir/backup.XXXXXXXX")
            echo "Saving existing configs to $backup_dir"
        fi
        mkdir -p -- "$backup_dir/$(dirname -- "$relative")"
        cp -a -- "$target" "$backup_dir/$relative"
    fi
    ln -sfnT -- "$source_file" "$target"
    linked=$((linked + 1))
done
printf '  Linked %d files. %d already in place.\n' "$linked" "$((${#configs[@]} - linked))"
# Dunst discovers dunstrc.d only beside the base dunstrc it selects.
dunst_config=$config_dir/dunst/dunstrc
if [[ ! -e $dunst_config && ! -L $dunst_config ]]; then
    touch -- "$dunst_config"
fi
# Remove only the retired color scheme link created by this checkout.
old_colors=${XDG_DATA_HOME:-$HOME/.local/share}/color-schemes/GruvboxRetro.colors
if [[ -L $old_colors && $(readlink -- "$old_colors") == "$repo_dir/configs/color-schemes/GruvboxRetro.colors" ]]; then
    unlink -- "$old_colors"
fi
# nwg-displays backs up this file before asking the user to confirm a layout.
# Give its first change a nonempty default to restore on cancellation.
monitor_config=$config_dir/hypr/monitors.lua
if [[ ! -e $monitor_config && ! -L $monitor_config ]]; then
    printf '%s\n' '-- Monitor layout managed locally by nwg-displays.' > "$monitor_config"
fi
old_wallpaper=$config_dir/hypr/gruvbox-retro.jpg
if [[ -L $old_wallpaper && $(readlink -- "$old_wallpaper") == "$repo_dir/configs/hypr/gruvbox-retro.jpg" ]]; then
    unlink -- "$old_wallpaper"
fi
systemctl --user daemon-reload

printf '  Applying HyDE’s Gruvbox Retro theme to GTK apps and setting the dark color preference.\n'
gtk_theme=Gruvbox-Retro-hypr-arch-vm
gtk_theme_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}/themes/$gtk_theme
mkdir -p -- "$gtk_theme_dir"
tar -xzf "$repo_dir/themes/Gtk_GruvboxRetro.tar.gz" -C "$gtk_theme_dir" \
    --strip-components=1 --no-same-owner --no-same-permissions \
    Gruvbox-Retro/gtk-3.0 Gruvbox-Retro/gtk-4.0
icon_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}/icons
mkdir -p -- "$icon_dir"
tar -xzf "$repo_dir/themes/Icon_Gruvbox.tar.gz" -C "$icon_dir" \
    --no-same-owner --no-same-permissions Gruvbox-Plus-Dark
sudo install -d -m 0755 /usr/share/icons
sudo tar -xzf "$repo_dir/themes/Cursor_Gruvbox.tar.gz" -C /usr/share/icons \
    --no-same-owner --no-same-permissions Gruvbox-Retro
gsettings set org.gnome.desktop.interface cursor-theme Gruvbox-Retro
gsettings set org.gnome.desktop.interface cursor-size 20
gsettings set org.gnome.desktop.interface icon-theme Gruvbox-Plus-Dark
/usr/bin/python3 "$repo_dir/scripts/qt6ct-settings.py" defaults "$config_dir"
gio mime inode/directory thunar.desktop
gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme"
gsettings set org.gnome.desktop.interface color-scheme prefer-dark

step "Graphical login" "Installing HyDE’s Corners greeter with Gruvbox Retro colors and enabling SDDM."
theme_dir=/usr/share/sddm/themes/gruvbox-retro
theme_source=$repo_dir/sddm/gruvbox-retro
sudo install -d -m 0755 "$theme_dir" "$theme_dir/components" "$theme_dir/icons"
sudo install -m 0644 "$theme_source"/components/*.qml "$theme_dir/components/"
sudo install -m 0644 "$theme_source"/icons/*.svg "$theme_dir/icons/"
sudo install -m 0644 "$theme_source"/{Main.qml,metadata.desktop,theme.conf,LICENSE} \
    "$repo_dir/configs/hypr/wallpapers/misty_forest.jpg" "$theme_dir/"
sudo install -Dm644 "$repo_dir/sddm/90-hypr-arch-vm.conf" /etc/sddm.conf.d/90-hypr-arch-vm.conf
sudo systemctl enable sddm.service

step "Network and Bluetooth" "Enabling NetworkManager and BlueZ for the desktop applets."
sudo systemctl enable --now NetworkManager.service bluetooth.service

step "Environment packages" "Installing personal applications and tools with pacman."
install_list packages/environment.txt sudo pacman -S
systemctl --user enable --now gcr-ssh-agent.socket gnome-keyring-daemon.socket

step "Login shell" "Checking the login shell for your desktop account."
if command -v zsh >/dev/null; then
    # .zshenv can set ZDOTDIR without exporting it to this Bash process.
    zsh_dir=$(zsh -c 'print -rn -- "${ZDOTDIR:-$HOME}"')
    mkdir -p -- "$zsh_dir"
    zsh_rc=$zsh_dir/.zshrc
    shell_hook='[[ -r "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/interactive.zsh" ]] && source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/interactive.zsh"'
    if [[ ! -f $zsh_rc ]] || ! grep -Fxq -- "$shell_hook" "$zsh_rc"; then
        printf '\n%s\n' "$shell_hook" >> "$zsh_rc"
        printf '  Enabled the Zsh defaults and Yazi shortcut in %s.\n' "$zsh_rc"
    fi
fi
desktop_user=$(id -un)
login_shell=$(getent passwd "$desktop_user" | cut -d: -f7)
if [[ -x /usr/bin/zsh && $login_shell != /usr/bin/zsh && $login_shell != /bin/zsh ]]; then
    printf 'Setting Zsh as the login shell for %s.\n' "$desktop_user"
    sudo chsh -s /usr/bin/zsh "$desktop_user"
elif [[ $login_shell == /usr/bin/zsh || $login_shell == /bin/zsh ]]; then
    printf '  %s already uses Zsh.\n' "$desktop_user"
else
    printf '  Zsh is unavailable. Current shell for %s: %s\n' "$desktop_user" "$login_shell"
fi

step "KVM virtualization" "Installing QEMU and configuring the system libvirt connection and default NAT network."
install_list packages/kvm.txt sudo pacman -S
sudo systemctl enable --now libvirtd.service
sudo usermod -aG libvirt "$desktop_user"
virsh_system=(sudo virsh --connect qemu:///system)
networks=$("${virsh_system[@]}" net-list --all --name)
if ! grep -Fxq default <<< "$networks"; then
    "${virsh_system[@]}" net-define /usr/share/libvirt/networks/default.xml
fi
"${virsh_system[@]}" net-autostart default
active_networks=$("${virsh_system[@]}" net-list --name)
if ! grep -Fxq default <<< "$active_networks"; then
    "${virsh_system[@]}" net-start default
fi
# Read the live definition because an existing default network can use a custom bridge.
nat_bridge=$("${virsh_system[@]}" net-dumpxml default | python3 -c '
import sys
import xml.etree.ElementTree as ET

network = ET.parse(sys.stdin)
if network.find("./forward[@mode=\"nat\"]") is not None:
    print(network.find("bridge").attrib["name"])
')
if [[ -n $nat_bridge ]] && command -v ufw >/dev/null; then
    sudo ufw allow in on "$nat_bridge" proto udp from 0.0.0.0/0 port 68 to any port 67
    sudo ufw allow in on "$nat_bridge" proto udp from 0.0.0.0/0 to any port 53
    sudo ufw allow in on "$nat_bridge" proto tcp from 0.0.0.0/0 to any port 53
    sudo ufw route allow in on "$nat_bridge" from 0.0.0.0/0
fi
if [[ ! -c /dev/kvm ]]; then
    echo "KVM acceleration is unavailable. Check virtualization in firmware or nested virtualization on the outer host."
fi

if [[ $with_nvidia == true ]]; then
    step "NVIDIA driver and compute" "Installing nvidia-open, nvidia-utils, CUDA, cuDNN, the Ollama CUDA backend, and the NVIDIA Container Toolkit."
    install_list packages/nvidia.txt sudo pacman -S
fi

step "AUR packages" "Installing the environment's AUR packages with yay."
install_list packages/environment-aur.txt yay -S

printf '\nSetup complete. Reboot and select Hyprland in SDDM.\n'
printf '  Super+T  Terminal    Super+A  Applications    Super+L  Lock\n'
