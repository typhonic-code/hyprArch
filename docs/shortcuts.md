# Shortcut guide

Press **Super+/** to search in Rofi, or run `shortcuts` in Zsh. Try `shortcuts history` or `shortcuts yazi`. **Esc** closes either guide. Selecting a row never runs its action.

The desktop table shows the bindings shipped with this checkout. Both menus use live Hyprland bindings when available. **Setup** marks configured controls and **Default** marks app defaults (shown with an asterisk in the menus). Personal settings can change them.

Use the default Zsh Emacs keymap for the shell shortcuts. In tmux, release **Ctrl+B** before pressing the next key. Start in Normal mode for Neovim commands unless indicated otherwise.

Generated from [hyprland.lua](../configs/hypr/hyprland.lua) and [shortcuts.tsv](../configs/hypr/shortcuts.tsv). Run `nvim --headless -u NONE -l scripts/shortcuts.lua` from the repository root to refresh this page.

[Hyprland](#hyprland) · [Rofi](#rofi) · [Waybar](#waybar) · [Kitty](#kitty) · [Zsh](#zsh) · [Fzf](#fzf) · [Zoxide](#zoxide) · [Yazi](#yazi) · [Tmux](#tmux) · [Neovim](#neovim)

## Hyprland

| Keys or command | Action | Source |
| --- | --- | --- |
| `Alt+F4` | Close focused window | Setup |
| `Ctrl+Alt+Delete` | Open logout menu | Setup |
| `F10` | Mute or unmute speakers | Setup |
| `F11` | Lower volume | Setup |
| `F12` | Raise volume | Setup |
| `Print` | Capture all monitors | Setup |
| `Super+0` | Switch to workspace 10 | Setup |
| `Super+1` | Switch to workspace 1 | Setup |
| `Super+2` | Switch to workspace 2 | Setup |
| `Super+3` | Switch to workspace 3 | Setup |
| `Super+4` | Switch to workspace 4 | Setup |
| `Super+5` | Switch to workspace 5 | Setup |
| `Super+6` | Switch to workspace 6 | Setup |
| `Super+7` | Switch to workspace 7 | Setup |
| `Super+8` | Switch to workspace 8 | Setup |
| `Super+9` | Switch to workspace 9 | Setup |
| `Super+A` | Open app launcher | Setup |
| `Super+Alt+0` | Send window to workspace 10 without following | Setup |
| `Super+Alt+1` | Send window to workspace 1 without following | Setup |
| `Super+Alt+2` | Send window to workspace 2 without following | Setup |
| `Super+Alt+3` | Send window to workspace 3 without following | Setup |
| `Super+Alt+4` | Send window to workspace 4 without following | Setup |
| `Super+Alt+5` | Send window to workspace 5 without following | Setup |
| `Super+Alt+6` | Send window to workspace 6 without following | Setup |
| `Super+Alt+7` | Send window to workspace 7 without following | Setup |
| `Super+Alt+8` | Send window to workspace 8 without following | Setup |
| `Super+Alt+9` | Send window to workspace 9 without following | Setup |
| `Super+Alt+F4` | Force-kill focused window | Setup |
| `Super+Alt+P` | Capture focused monitor | Setup |
| `Super+Alt+S` | Send window to scratchpad without following | Setup |
| `Super+B` | Open default browser | Setup |
| `Super+Ctrl+Alt+Left` | Move window to previous workspace | Setup |
| `Super+Ctrl+Alt+Right` | Move window to next workspace | Setup |
| `Super+Ctrl+Left` | Previous workspace | Setup |
| `Super+Ctrl+P` | Freeze screen and capture a region | Setup |
| `Super+Ctrl+Right` | Next workspace | Setup |
| `Super+Ctrl+Shift+Down` | Move window down | Setup |
| `Super+Ctrl+Shift+Left` | Move window left | Setup |
| `Super+Ctrl+Shift+Right` | Move window right | Setup |
| `Super+Ctrl+Shift+Up` | Move window up | Setup |
| `Super+D` | Toggle voice dictation (optional Voxtype) | Setup |
| `Super+Delete` | Exit session | Setup |
| `Super+Down` | Focus window down | Setup |
| `Super+E` | Open file manager | Setup |
| `Super+L` | Lock screen | Setup |
| `Super+Left` | Focus window left | Setup |
| `Super+P` | Capture a region to file and clipboard | Setup |
| `Super+Q` | Close focused window | Setup |
| `Super+Right` | Focus window right | Setup |
| `Super+S` | Show or hide scratchpad | Setup |
| `Super+Shift+0` | Move window to workspace 10 | Setup |
| `Super+Shift+1` | Move window to workspace 1 | Setup |
| `Super+Shift+2` | Move window to workspace 2 | Setup |
| `Super+Shift+3` | Move window to workspace 3 | Setup |
| `Super+Shift+4` | Move window to workspace 4 | Setup |
| `Super+Shift+5` | Move window to workspace 5 | Setup |
| `Super+Shift+6` | Move window to workspace 6 | Setup |
| `Super+Shift+7` | Move window to workspace 7 | Setup |
| `Super+Shift+8` | Move window to workspace 8 | Setup |
| `Super+Shift+9` | Move window to workspace 9 | Setup |
| `Super+Shift+D` | Open display settings | Setup |
| `Super+Shift+Down` | Resize window down | Setup |
| `Super+Shift+E` | Find a file | Setup |
| `Super+Shift+Left` | Resize window left | Setup |
| `Super+Shift+P` | Pick and copy a color | Setup |
| `Super+Shift+Print` | Annotate a region in Satty | Setup |
| `Super+Shift+Q` | Close focused window | Setup |
| `Super+Shift+Right` | Resize window right | Setup |
| `Super+Shift+S` | Move window to scratchpad and follow | Setup |
| `Super+Shift+Up` | Resize window up | Setup |
| `Super+Shift+W` | Choose wallpaper | Setup |
| `Super+Space` | Open app launcher | Setup |
| `Super+T` | Open terminal | Setup |
| `Super+Tab` | List open windows | Setup |
| `Super+Up` | Focus window up | Setup |
| `Super+Left drag` | Drag window | Setup |
| `Super+Right drag` | Resize window | Setup |
| `Super+Wheel down` | Next occupied workspace | Setup |
| `Super+Wheel up` | Previous occupied workspace | Setup |
| `Super+/` | Show keyboard shortcuts | Setup |
| `XF86AudioLowerVolume` | Lower volume | Setup |
| `XF86AudioMicMute` | Mute or unmute microphone | Setup |
| `XF86AudioMute` | Mute or unmute speakers | Setup |
| `XF86AudioNext` | Next track | Setup |
| `XF86AudioPause` | Play or pause media | Setup |
| `XF86AudioPlay` | Play or pause media | Setup |
| `XF86AudioPrev` | Previous track | Setup |
| `XF86AudioRaiseVolume` | Raise volume | Setup |
| `XF86MonBrightnessDown` | Brightness down | Setup |
| `XF86MonBrightnessUp` | Brightness up | Setup |

## Rofi

| Keys or command | Action | Source |
| --- | --- | --- |
| `Type` | Filter the list by name or action | Default |
| `Up / Down` | Move through results | Default |
| `Enter` | Choose a result or dismiss the shortcut guide | Default |
| `Esc` | Close without choosing | Default |

## Waybar

| Keys or command | Action | Source |
| --- | --- | --- |
| `Click memory` | Toggle memory usage between units and percent | Setup |
| `Scroll clock` | Browse calendar months | Setup |
| `Right-click clock` | Switch between month and year views | Setup |
| `Scroll speaker` | Adjust volume | Setup |
| `Click speaker` | Toggle mute | Setup |
| `Right-click speaker` | Open the audio mixer | Setup |
| `Click Bluetooth` | Open Bluetooth manager | Setup |
| `Click power` | Open session controls | Setup |
| `Right-click power` | Open the compact power menu | Setup |

## Kitty

| Keys or command | Action | Source |
| --- | --- | --- |
| `Ctrl+Shift+C` | Copy selection to clipboard | Default |
| `Ctrl+Shift+V` | Paste from clipboard | Default |
| `Ctrl+Shift+H` | Browse scrollback history | Default |
| `Ctrl+Shift+T` | Open a new tab | Default |
| `Ctrl+Shift+Left / Right` | Switch to previous or next tab | Default |
| `Ctrl+Shift+Enter` | Open a window in the current tab | Default |
| `Ctrl+Shift+L` | Cycle window layouts | Default |
| `Ctrl+Shift+] / [` | Focus next or previous window | Default |
| `Ctrl+Shift+W` | Close the current window | Default |
| `Ctrl+Shift+= / -` | Increase or decrease font size | Default |
| `Ctrl+Shift+Backspace` | Reset font size | Default |

## Zsh

| Keys or command | Action | Source |
| --- | --- | --- |
| `Ctrl+Left / Ctrl+Right` | Move backward or forward by word | Setup |
| `Ctrl+Backspace / Ctrl+H` | Delete the previous word | Setup |
| `Ctrl+Delete` | Delete the next word | Setup |
| `Home / End` | Jump to start or end of line | Setup |
| `Up / Down` | Search history by prefix or browse on an empty line | Setup |
| `Tab / Shift+Tab` | Complete or cycle forward and backward | Setup |
| `Right at end of line` | Accept the autosuggestion | Setup |
| `Ctrl+A / Ctrl+E` | Jump to start or end of line | Default |
| `Ctrl+U / Ctrl+K` | Erase the line or delete to the end | Default |
| `Ctrl+Y` | Paste the last text cut in the shell | Default |
| `Ctrl+L` | Clear the terminal display | Default |
| `sa` | Load default SSH keys into the agent | Setup |
| `shortcuts [query]` | Search this guide with fzf | Setup |

## Fzf

| Keys or command | Action | Source |
| --- | --- | --- |
| `Ctrl+R` | Search Zsh command history | Setup |
| `Ctrl+T` | Find files and insert paths in Zsh | Setup |
| `Alt+C` | Find a directory and enter it in Zsh | Setup |
| `Ctrl+N / Ctrl+P` | Move down or up through results | Default |
| `Esc` | Cancel the search | Default |

## Zoxide

| Keys or command | Action | Source |
| --- | --- | --- |
| `z <name>` | Jump to a previously visited directory | Setup |
| `zi` | Choose a directory interactively with fzf | Setup |

## Yazi

| Keys or command | Action | Source |
| --- | --- | --- |
| `y [path]` | Open the file manager from Zsh | Setup |
| `q` | Quit and change the shell directory when started with y | Setup |
| `Q` | Quit without changing the shell directory | Setup |
| `h / l` | Go to the parent or enter a directory | Default |
| `j / k` | Move down or up | Default |
| `Enter` | Open selected files | Default |
| `Space` | Toggle selection | Default |
| `.` | Toggle hidden files | Default |
| `/` | Find an entry by name | Default |
| `y / x` | Copy or cut selected files | Default |
| `p` | Paste files | Default |
| `r` | Rename an entry | Default |
| `d` | Move selected files to trash | Default |
| `~` | Open help | Default |

## Tmux

| Keys or command | Action | Source |
| --- | --- | --- |
| `Ctrl+B then c` | Create a window | Default |
| `Ctrl+B then n / p` | Next or previous window | Default |
| `Ctrl+B then %` | Split into left and right panes | Default |
| `Ctrl+B then "` | Split into top and bottom panes | Default |
| `Ctrl+B then Arrow` | Focus a neighboring pane | Default |
| `Ctrl+B then z` | Toggle pane zoom | Default |
| `Ctrl+B then [` | Enter copy mode to browse scrollback | Default |
| `Ctrl+B then d` | Detach from the session | Default |
| `tmux attach` | Reattach from the shell | Default |
| `Ctrl+B then ?` | List key bindings | Default |

## Neovim

| Keys or command | Action | Source |
| --- | --- | --- |
| `Esc` | Return to Normal mode from Insert mode | Default |
| `i / a` | Insert before or after the cursor | Default |
| `h j k l` | Move left, down, up or right | Default |
| `w / b` | Move ahead or back by word | Default |
| `gg / G` | Jump to the first or last line | Default |
| `/text then Enter` | Search forward for text | Default |
| `n / N` | Repeat search or reverse its direction | Default |
| `u / Ctrl+R` | Undo or redo | Default |
| `yy / dd` | Copy or cut the current line | Default |
| `p` | Paste after the cursor | Default |
| `:split / :vsplit` | Split horizontally or vertically | Default |
| `Ctrl+W then h j k l` | Focus a neighboring split by direction | Default |
| `:w / :q / :wq` | Save, quit or save and quit | Default |
