hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("SSH_AUTH_SOCK", os.getenv("XDG_RUNTIME_DIR") .. "/gcr/ssh")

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
local software_cursor = io.open(hypr_dir .. "software-cursor-enabled", "r")
if software_cursor then
    software_cursor:close()
    hl.config({ cursor = { no_hardware_cursors = 1 } })
end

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
    hl.exec_cmd("hyprctl setcursor Gruvbox-Retro 20")
    hl.exec_cmd([[waybar -c "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/config.jsonc"]])
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --no-automount --smart-tray --appindicator --file-manager thunar")
    hl.exec_cmd("dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE SSH_AUTH_SOCK && systemctl --user start hyprpolkitagent.service hypr-arch-wallpaper.service")
end)

local function bind(keys, action, description)
    hl.bind(keys, action, {description = description})
end

bind("SUPER + Q", hl.dsp.window.close(), "Close focused window")
bind("SUPER + T", hl.dsp.exec_cmd("kitty"), "Open terminal")
bind("SUPER + B", hl.dsp.exec_cmd([[gtk-launch "$(xdg-settings get default-web-browser)"]]), "Open default browser")
bind("SUPER + Tab", hl.dsp.exec_cmd("rofi -show window"), "List open windows")
bind("SUPER + SPACE", hl.dsp.exec_cmd([[rofi -show drun -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/launcher.rasi"]]), "Open app launcher")
bind("SUPER + A", hl.dsp.exec_cmd([[rofi -show drun -theme "${XDG_CONFIG_HOME:-$HOME/.config}/rofi/launcher.rasi"]]), "Open app launcher")
bind("SUPER + SHIFT + W", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" pick]]), "Choose wallpaper")
bind("SUPER + L", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/wallpaper.sh" lock]]), "Lock screen")
bind("SUPER + SHIFT + Q", hl.dsp.window.close(), "Close focused window")
bind("ALT + F4", hl.dsp.window.close(), "Close focused window")
bind("SUPER + ALT + F4", hl.dsp.window.kill(), "Force-kill focused window")
bind("CTRL + ALT + Delete", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/waybar/power-menu/menu.py"]]), "Open logout menu")
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), {description = "Drag window", mouse = true})
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), {description = "Resize window", mouse = true})
bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("rofi -show recursivebrowser"), "Find a file")
bind("SUPER + Delete", hl.dsp.exit(), "Exit session")

bind("SUPER + slash", hl.dsp.exec_cmd([["${XDG_CONFIG_HOME:-$HOME/.config}/hypr/shortcut-help.py"]]), "Show keyboard shortcuts")
local voxtype_enabled = io.open(config_home .. "/voxtype/hyprland-enabled", "r")
if voxtype_enabled then
    voxtype_enabled:close()
    bind("SUPER + D", hl.dsp.exec_cmd("voxtype record toggle"), "Toggle voice dictation")
end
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

local arrows = {
    Left = {direction = "l", x = -30, y = 0},
    Right = {direction = "r", x = 30, y = 0},
    Up = {direction = "u", x = 0, y = -30},
    Down = {direction = "d", x = 0, y = 30},
}
for key, step in pairs(arrows) do
    local delta = {x = step.x, y = step.y, relative = true}
    bind("SUPER + " .. key, hl.dsp.focus({direction = step.direction}), "Focus window " .. key:lower())
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.resize(delta),
        {description = "Resize window " .. key:lower(), repeating = true})
    hl.bind("SUPER + CTRL + SHIFT + " .. key, function()
        local window = hl.get_active_window()
        if window then
            hl.dispatch(hl.dsp.window.move(window.floating and delta or {direction = step.direction}))
        end
    end, {description = "Move window " .. key:lower(), repeating = true})
end

bind("SUPER + CTRL + Left", hl.dsp.focus({workspace = "r-1"}), "Previous workspace")
bind("SUPER + CTRL + Right", hl.dsp.focus({workspace = "r+1"}), "Next workspace")
bind("SUPER + CTRL + ALT + Left", hl.dsp.window.move({workspace = "r-1"}), "Move window to previous workspace")
bind("SUPER + CTRL + ALT + Right", hl.dsp.window.move({workspace = "r+1"}), "Move window to next workspace")
bind("SUPER + mouse_up", hl.dsp.focus({workspace = "e-1"}), "Previous occupied workspace")
bind("SUPER + mouse_down", hl.dsp.focus({workspace = "e+1"}), "Next occupied workspace")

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
