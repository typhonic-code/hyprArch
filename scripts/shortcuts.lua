-- Run from the checkout with nvim --headless -u NONE -l scripts/shortcuts.lua
-- Collect hl.bind calls without starting a session or reading machine-local files.
local desktop = {}
local function ignore() end
local dispatcher = setmetatable({}, {__index = function() return ignore end})
local hl = {
    config = ignore, env = ignore, on = ignore, layer_rule = ignore,
    dsp = {window = dispatcher, workspace = dispatcher, exec_cmd = ignore, focus = ignore, exit = ignore},
    bind = function(keys, _, options)
        local action = options.description
        if keys == "SUPER + D" then action = action .. " (optional Voxtype)" end
        table.insert(desktop, {keys, action})
    end,
}
local config = assert(loadfile("configs/hypr/hyprland.lua"))
setfenv(config, {
    hl = hl, os = {getenv = function() return "" end},
    io = {open = function(path)
        if path:match("/voxtype/hyprland%-enabled$") then return {close = ignore} end
    end},
    ipairs = ipairs, pairs = pairs, tostring = tostring,
})
config()
-- Lua's pairs order varies across runs.
table.sort(desktop, function(a, b) return a[1] < b[1] end)

local lines = {
    "# Shortcut guide", "",
    "Press **Super+/** to search in Rofi, or run `shortcuts` in Zsh. Try `shortcuts history` or `shortcuts yazi`. **Esc** closes either guide. Selecting a row never runs its action.", "",
    "The desktop table shows the bindings shipped with this checkout. Both menus use live Hyprland bindings when available. **Setup** marks configured controls and **Default** marks app defaults (shown with an asterisk in the menus). Personal settings can change them.", "",
    "Use the default Zsh Emacs keymap for the shell shortcuts. In tmux, release **Ctrl+B** before pressing the next key. Start in Normal mode for Neovim commands unless indicated otherwise.", "",
    "Generated from [hyprland.lua](../configs/hypr/hyprland.lua) and [shortcuts.tsv](../configs/hypr/shortcuts.tsv). Run `nvim --headless -u NONE -l scripts/shortcuts.lua` from the repository root to refresh this page.", "",
}
local function add(text) table.insert(lines, text) end
local function heading(tool)
    add("## " .. tool)
    add("")
    add("| Keys or command | Action | Source |")
    add("| --- | --- | --- |")
end
local function row(key, action, source)
    add(("| `%s` | %s | %s |"):format(key, action, source))
end

local entries = vim.fn.readfile("configs/hypr/shortcuts.tsv")
table.remove(entries, 1)
local previous
local sections = {"[Hyprland](#hyprland)"}
for _, entry in ipairs(entries) do
    local tool = entry:match("^[^\t]+")
    if tool ~= previous then
        table.insert(sections, ("[%s](#%s)"):format(tool, tool:lower()))
        previous = tool
    end
end
add(table.concat(sections, " · "))
add("")
heading("Hyprland")
local names = {slash = "/", ["mouse:272"] = "Left drag", ["mouse:273"] = "Right drag",
               mouse_up = "Wheel up", mouse_down = "Wheel down"}
for _, bind in ipairs(desktop) do
    local keys = bind[1]:gsub(" +%+ +", "+")
    keys = keys:gsub("[^+]+", function(key)
        return names[key] or (key:match("^%u%u+$") and key:sub(1, 1) .. key:sub(2):lower()) or key
    end)
    row(keys, bind[2], "Setup")
end
previous = nil
for _, entry in ipairs(entries) do
    local tool, keys, action, source = unpack(vim.split(entry, "\t"))
    if tool ~= previous then
        add("")
        heading(tool)
        previous = tool
    end
    row(keys, action, source)
end
assert(vim.fn.writefile(lines, "docs/shortcuts.md") == 0)
