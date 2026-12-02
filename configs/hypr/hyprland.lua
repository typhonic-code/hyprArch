hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

local active = {colors = {"rgba(90ceaaff)", "rgba(ecd3a0ff)"}, angle = 45}
local inactive = {colors = {"rgba(1e8b50d9)", "rgba(50b050d9)"}, angle = 45}

hl.config({
    general = {
        gaps_in = 3, gaps_out = 8, border_size = 2, resize_on_border = true,
        layout = "dwindle",
        col = {active_border = active, inactive_border = inactive},
    },
    group = {
        col = {
            border_active = active, border_inactive = inactive,
            border_locked_active = active, border_locked_inactive = inactive,
        },
    },
    decoration = {
        rounding = 3,
        shadow = {enabled = false},
        blur = {enabled = true, size = 4, passes = 2, ignore_opacity = true},
    },
})

-- nwg-displays saves these per machine, alongside this config.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local hypr_dir = config_home .. "/hypr/"
for _, filename in ipairs({"monitors.lua", "workspaces.lua"}) do
    local path = hypr_dir .. filename
    local file = io.open(path, "r")
    if file then
        file:close()
        local ok, err = pcall(dofile, path)
        if not ok then
            print("Failed to load " .. path .. ": " .. tostring(err))
        end
    end
end

hl.layer_rule({name = "retro-waybar-blur", match = {namespace = "waybar"}, blur = true})

hl.on("hyprland.start", function()
    hl.exec_cmd([[waybar -c "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/config.jsonc"]])
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --no-automount --smart-tray --appindicator --file-manager thunar")
    hl.exec_cmd("dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprpolkitagent.service hypr-arch-wallpaper.service")
end)

local function bind(keys, action, description)
    hl.bind(keys, action, {description = description})
end

bind("SUPER + Q", hl.dsp.exec_cmd("kitty"), "Open terminal")
bind("SUPER + T", hl.dsp.exec_cmd("kitty"), "Open terminal")
bind("SUPER + SPACE", hl.dsp.exec_cmd([[rofi -show drun -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/launcher.rasi"]]), "Open app launcher")
bind("SUPER + A", hl.dsp.exec_cmd([[rofi -show drun -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/launcher.rasi"]]), "Open app launcher")
bind("SUPER + SHIFT + W", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" pick]]), "Choose wallpaper")
bind("SUPER + L", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock]]), "Lock screen")
bind("SUPER + SHIFT + Q", hl.dsp.window.close(), "Close focused window")
bind("SUPER + SHIFT + E", hl.dsp.exit(), "Exit session")

bind("SUPER + slash", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/shortcut-help.py"]]), "Show keyboard shortcuts")
bind("SUPER + SHIFT + D", hl.dsp.exec_cmd("nwg-displays"), "Open display settings")
bind("SUPER + E", hl.dsp.exec_cmd("thunar"), "Open file manager")

local capture = [["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/screenshot.sh" ]]
bind("SUPER + P", hl.dsp.exec_cmd(capture .. "region"), "Capture a region to file and clipboard")
bind("SUPER + CTRL + P", hl.dsp.exec_cmd(capture .. "freeze"), "Freeze screen and capture a region")
bind("SUPER + ALT + P", hl.dsp.exec_cmd(capture .. "output"), "Capture focused monitor")
bind("Print", hl.dsp.exec_cmd(capture .. "all"), "Capture all monitors")
bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd(capture .. "annotate"), "Annotate a region in Satty")
bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("hyprpicker -an"), "Pick and copy a color")

local function media(keys, command, description, repeating)
    for _, key in ipairs(keys) do
        hl.bind(key, hl.dsp.exec_cmd(command), {description = description, locked = true, repeating = repeating or false})
    end
end
media({"XF86AudioMute", "F10"}, "pamixer --toggle-mute", "Mute or unmute speakers")
media({"XF86AudioLowerVolume", "F11"}, "pamixer --decrease 5", "Lower volume", true)
media({"XF86AudioRaiseVolume", "F12"}, "pamixer --increase 5", "Raise volume", true)
media({"XF86AudioMicMute"}, "pamixer --default-source --toggle-mute", "Mute or unmute microphone")
media({"XF86AudioPlay", "XF86AudioPause"}, "playerctl play-pause", "Play or pause media")
media({"XF86AudioNext"}, "playerctl next", "Next track")
media({"XF86AudioPrev"}, "playerctl previous", "Previous track")

-- Match HyDE's brightness keys, including repeat and use on the lock screen.
for key, direction in pairs({XF86MonBrightnessUp = "up", XF86MonBrightnessDown = "down"}) do
    local command = [["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/brightness.sh" ]] .. direction
    hl.bind(key, hl.dsp.exec_cmd(command), {description = "Brightness " .. direction, repeating = true, locked = true})
end

for key, direction in pairs({Left = "l", Right = "r", Up = "u", Down = "d"}) do
    bind("SUPER + " .. key, hl.dsp.focus({direction = direction}), "Focus window " .. key:lower())
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({direction = direction}), "Move window " .. key:lower())
end

bind("SUPER + S", hl.dsp.workspace.toggle_special(), "Show or hide scratchpad")
bind("SUPER + SHIFT + S", hl.dsp.window.move({workspace = "special"}), "Move window to scratchpad and follow")
bind("SUPER + ALT + S", hl.dsp.window.move({workspace = "special", follow = false}), "Send window to scratchpad without following")

-- HyDE's number-row shortcuts use 0 for workspace 10.
for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    bind("SUPER + " .. key, hl.dsp.focus({workspace = workspace}), "Switch to workspace " .. workspace)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({workspace = workspace}), "Move window to workspace " .. workspace)
    bind("SUPER + ALT + " .. key, hl.dsp.window.move({workspace = workspace, follow = false}), "Send window to workspace " .. workspace .. " without following")
end
