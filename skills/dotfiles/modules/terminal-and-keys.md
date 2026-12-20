# Terminal Stack and 3-Layer Keybindings

## Platform scope

GUI workstations on Linux and macOS. `keyd` is Linux-only; macOS uses Karabiner-Elements or keyboard firmware for the same modifier contract.

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `herdr`, `fzf`, and `jq` (required by `tui-launcher.sh` and Herdr pane rotation).
- [`shell.md`](shell.md) for `xterm-direct` Emacs TTY support and `mise` shims on `PATH`.
- [`../templates/themes/modus-operandi-tinted.md`](../templates/themes/modus-operandi-tinted.md) for the shared light palette.

## 3-Layer Keybinding Contract

Keep three non-overlapping modifier layers aligned across any host:
1. **OS / WM layer (`Super` / `Mod`)**: spatial right-hand inverted-T (`I`/`J`/`K`/`L`) for windows and workspaces (see [`desktop-wayland.md`](desktop-wayland.md)).
2. **Terminal multiplexer layer (`Hyper` = Right Alt = `Ctrl+Alt+Super`)**: Ghostty intercepts Hyper chords and sends Herdr's `Ctrl-T` (`\x14`) prefix sequences:
   - Left-hand inverted-T (`E`/`S`/`D`/`F`) for workspaces (`H-e`/`H-d`) and tabs (`H-s`/`H-f`, `Shift` to reorder), `H-o`/`H-O` pane cycle/rotate, `H-1..7` direct tabs, `H-space` TUI launcher, `H-r` reviewr, `H-q` close, `H-m` zoom, `H-c` copy mode, `H-b` sidebar.
   - **Emacs-style `H-x` leader chords**: `H-x 2`/`3` split panes, `H-x t 2`/`0`/`r` create/close/rename tabs, `H-x 5 2`/`0`/`r` create/close/rename workspaces, `H-x b` workspace picker, `H-x x` goto workspace, `C-g` or `Esc` to cancel.
3. **Editor layer (`Ctrl` / `Meta`, Caps Lock = `Ctrl`/`Esc`)**: Emacs keeps standard `C-x`, `C-c`, `M-j`/`M-l`, `M-o`/`M-O` without colliding with Layers 1 or 2.

## Install

- **Ghostty**: Arch `pacman -S ghostty`; macOS `brew install --cask ghostty`; Debian/Ubuntu/Fedora via official packages or build instructions.
- **Herdr**: `github:ogulcancelik/herdr` via `mise` (see [`packages-and-mise.md`](packages-and-mise.md)).
- **Keyboard remapping**:
  - **Linux**: `keyd` (`pacman -S keyd`, or distro package / source build).
  - **macOS**: Karabiner-Elements (`brew install --cask karabiner-elements`) or hardware firmware.
  - **ZSA Voyager**: see [`zsa-voyager.md`](zsa-voyager.md) for custom QMK firmware (`Ctrl+Alt+Super` hold / `Esc` tap) and `zapp` flashing. When using `keyd` on Linux alongside a Voyager, scope `keyd`'s `[ids]` to the built-in keyboard (or exclude the Voyager USB ID) so `keyd` does not double-remap Voyager keys.
- **Fonts**: JetBrains Mono + JetBrains Mono Nerd Font (see [`desktop-wayland.md`](desktop-wayland.md) on Linux, or `brew install --cask font-jetbrains-mono font-jetbrains-mono-nerd-font` on macOS).

## Configure & adapt

### 1. Keyboard modifier remapping

- **Linux (`keyd`)**: ask before writing `/etc/keyd/default.conf` or enabling `keyd.service`. Inspect attached keyboard IDs with `sudo keyd monitor` (or use `*` if all keyboards should share the mapping; exclude external programmable keyboards like a ZSA Voyager if their firmware already sends Hyper/Ctrl-Esc):
  ```ini
  [ids]
  *

  [main]
  capslock = overload(control, esc)
  rightalt = layer(hyper)
  rightshift = rightshift

  [hyper:C-A-M]
  ```
  Then enable and start: `sudo systemctl enable --now keyd.service`.
- **macOS**: configure Karabiner-Elements with two rules: Caps Lock -> Left Control when held / Escape when tapped, and Right Option -> Left Control + Left Option + Left Command (matching Ghostty's `ctrl+alt+super`).

### 2. Ghostty

Write `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config` (on macOS, Ghostty also reads `~/Library/Application Support/com.mitchellh.ghostty/config`; prefer the XDG path or symlink/check whichever Ghostty loads on the host).

Resolve `<herdr-path>` dynamically at setup time (`mise which herdr` or `command -v herdr`, preferring `$HOME/.local/share/mise/shims/herdr` when `mise` manages it). Never hardcode another user's home path.

```ini
theme = Modus Operandi Tinted
adjust-cell-height = 15%
font-size = 11

# Resolved dynamically to this machine's herdr binary or mise shim
command = <herdr-path>

# Reset default keybinds so Ghostty never steals Emacs or Herdr keys
keybind = clear

quick-terminal-animation-duration = 0
keybind = "global:alt+space=toggle_quick_terminal"

# --- Herdr Hyper keybindings (Right Alt = ctrl+alt+super, prefix = Ctrl-T / \x14) ---

# Direct movement (left-hand inverted-T e/s/d/f + o for panes; Shift = move/swap)
keybind = "ctrl+alt+super+e=text:\x14{"
keybind = "ctrl+alt+super+d=text:\x14}"
keybind = "ctrl+alt+super+s=text:\x14p"
keybind = "ctrl+alt+super+f=text:\x14n"
keybind = "ctrl+alt+super+shift+s=text:\x14<"
keybind = "ctrl+alt+super+shift+f=text:\x14>"
keybind = "ctrl+alt+super+o=text:\x14o"
keybind = "ctrl+alt+super+shift+o=text:\x14O"

# Direct tabs (1-7)
keybind = "ctrl+alt+super+one=text:\x141"
keybind = "ctrl+alt+super+two=text:\x142"
keybind = "ctrl+alt+super+three=text:\x143"
keybind = "ctrl+alt+super+four=text:\x144"
keybind = "ctrl+alt+super+five=text:\x145"
keybind = "ctrl+alt+super+six=text:\x146"
keybind = "ctrl+alt+super+seven=text:\x147"

# Direct toggles / modes
keybind = "ctrl+alt+super+space=text:\x14 "
keybind = "ctrl+alt+super+q=text:\x14x"
keybind = "ctrl+alt+super+m=text:\x14z"
keybind = "ctrl+alt+super+c=text:\x14["
keybind = "ctrl+alt+super+b=text:\x14b"
keybind = "ctrl+alt+super+r=text:\x14r"

# --- Emacs-style H-x leader (one binding per structural action) ---

# Panes (Emacs windows)
keybind = "ctrl+alt+super+x>two=text:\x14-"
keybind = "ctrl+alt+super+x>three=text:\x14v"
keybind = "ctrl+alt+super+x>b=text:\x14w"
keybind = "ctrl+alt+super+x>x=text:\x14g"

# Tabs (H-x t)
keybind = "ctrl+alt+super+x>t>two=text:\x14c"
keybind = "ctrl+alt+super+x>t>zero=text:\x14X"
keybind = "ctrl+alt+super+x>t>r=text:\x14T"

# Workspaces (H-x 5)
keybind = "ctrl+alt+super+x>five>two=text:\x14N"
keybind = "ctrl+alt+super+x>five>zero=text:\x14D"
keybind = "ctrl+alt+super+x>five>r=text:\x14W"

# Cancel sequence (C-g / Esc)
keybind = "ctrl+alt+super+x>ctrl+g=ignore"
keybind = "ctrl+alt+super+x>escape=ignore"
keybind = "ctrl+alt+super+x>t>ctrl+g=ignore"
keybind = "ctrl+alt+super+x>t>escape=ignore"
keybind = "ctrl+alt+super+x>five>ctrl+g=ignore"
keybind = "ctrl+alt+super+x>five>escape=ignore"

# Clipboard (matches Voxtype terminal paste key)
keybind = "shift+insert=paste_from_clipboard"
# On macOS, also add super+v=paste_from_clipboard and super+c=copy_to_clipboard if desired

# Application control
keybind = "ctrl+alt+r=reload_config"
```

### 3. Herdr (`config.toml`, `tui-launcher.sh`, plugins)

Write `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/config.toml`, setting `default_shell` to the host's login shell (`command -v bash` or `$SHELL`):

```toml
onboarding = false

[theme]
name = "solarized-light"
auto_switch = false

# Ported from Modus Operandi Tinted
[theme.custom]
panel_bg = "#fbf7f0"
sidebar_bg = "#efe9dd"
active_row_bg = "#dfd5cf"
selection_bg = "#c9b9b0"
surface_dim = "#efe9dd"
surface0 = "#e0d4ce"
surface1 = "#dfd5cf"
overlay0 = "#9f9690"
overlay1 = "#78706a"
text = "#000000"
subtext0 = "#595959"
accent = "#0031a9"
blue = "#0031a9"
teal = "#005f5f"
green = "#006800"
yellow = "#6f5500"
peach = "#884900"
red = "#a60000"
mauve = "#531ab6"

[terminal]
default_shell = "<resolved-shell-path>"

[ui]
agent_panel_sort = "spaces"
status_indicators = "symbols"
prompt_new_workspace_name = true

[ui.sound]
enabled = false

[keys]
# Matches Ghostty's Ctrl-T prefix (\x14)
prefix = "ctrl+t"
cycle_pane_next   = "prefix+o"
move_tab_previous = "prefix+<"
move_tab_next     = "prefix+>"
open_worktree     = "prefix+shift+u"
previous_workspace = "prefix+{"
next_workspace     = "prefix+}"

[[keys.command]]
key = "prefix+shift+o"
type = "shell"
description = "rotate panes in current tab"
command = '''
set -- $(herdr pane layout ${HERDR_ACTIVE_PANE_ID:+--pane "$HERDR_ACTIVE_PANE_ID"} | jq -r '.result.layout.panes[].pane_id')
[ $# -lt 2 ] && exit 0
first=$1; shift
for p in "$@"; do
  herdr pane swap --source-pane "$first" --target-pane "$p" >/dev/null
done
'''

[[keys.command]]
key = "prefix+r"
type = "plugin_action"
command = "persiyanov.reviewr.toggle"

[[keys.command]]
key = "prefix+space"
type = "popup"
command = 'exec "${XDG_CONFIG_HOME:-$HOME/.config}/herdr/tui-launcher.sh"'
description = "TUI launcher"
width = "40%"
height = "35%"
```

Install the TUI launcher script:
- Copy [`../templates/herdr/tui-launcher.sh`](../templates/herdr/tui-launcher.sh) to `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/tui-launcher.sh` and `chmod +x` it.
- The script automatically shows only entries whose binaries exist on the host (`netpala`, `bluetui`, `wiremix`, `btop`, `k9s`, `bv`, and Emacs views `emacs`/`pass`/`git`/`agenda`/`journal`).

Install Herdr plugins (ask before running network installs):
- `persiyanov/herdr-reviewr` (side-by-side agent diff reviewer, triggered by `H-r`)
- `devashish2203/herdr-worktrunk` (worktree switcher/merger inside Herdr)
- Check `herdr plugin --help` for the exact install subcommand on the installed Herdr version.

## Verify

- `ghostty +validate-config` reports zero errors.
- `herdr --version` succeeds and `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/tui-launcher.sh` passes `sh -n` and is executable.
- On Linux with `keyd`: `sudo keyd check` passes and `systemctl is-active keyd.service` reports `active`.
