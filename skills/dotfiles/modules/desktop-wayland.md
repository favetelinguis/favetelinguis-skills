# Linux Wayland Desktop (Niri)

## Platform scope

Linux Wayland desktops only. Skip this module on macOS, X11-only, or headless hosts (on macOS, see [`terminal-and-keys.md`](terminal-and-keys.md) for replicating the 3-layer keybinding model).

## Dependencies

- [`terminal-and-keys.md`](terminal-and-keys.md) for Ghostty, Herdr, and the 3-layer keybinding contract.
- [`apps-and-ide.md`](apps-and-ide.md) (optional) for Zen Browser as default web handler.
- [`dictation-voxtype.md`](dictation-voxtype.md) (optional) for `Mod+H` / `Mod+Shift+H` voice dictation bindings.

## Install

Ask before installing packages. Arch Linux package names are listed below; map to equivalent packages on Fedora/Debian/Ubuntu.

- **Compositor and Wayland stack**: `niri`, `fuzzel`, `mako`, `swaylock`, `swayidle`, `wl-clipboard`, `cliphist`, `wtype`, `libnotify`, `xwayland-satellite`, `xdg-desktop-portal-gnome`, `xdg-utils`, `wayland-protocols`
- **Fonts**: `ttf-jetbrains-mono`, `ttf-jetbrains-mono-nerd`
- **Audio (PipeWire)**: `pipewire`, `pipewire-alsa`, `pipewire-jack`, `pipewire-pulse`, `wireplumber`, `gst-plugin-pipewire`
- **Mail (optional)**: `thunderbird`

## Configure & adapt

### 1. Niri (`~/.config/niri/config.kdl`)

Niri owns **Layer 1 (`Mod` / `Super`)** of the 3-layer keybinding model: right-hand inverted-T (`I`/`J`/`K`/`L`) for columns and workspaces, keeping `Hyper` (Herdr) and `Ctrl`/`Meta` (Emacs) completely collision-free.

- **Monitor outputs**: never hardcode `eDP-1` or monitor geometry. Omit `output` blocks on a fresh machine, or inspect live outputs with `niri msg outputs` and add host-specific `output` blocks interactively.
- **Keyboard layout**: configure `us,se` toggled via `grp:shifts_toggle` (ask the user if they want a different secondary layout).
- **Bindings and layout**:
  - `Mod+Space` -> `fuzzel`, `Mod+Alt+L` -> `swaylock`, `Mod+O` -> `toggle-overview`, `Shift+Mod+Q` -> `close-window`
  - `Mod+H` -> `voxtype record toggle`, `Mod+Shift+H` -> `voxtype record cancel` (when Voxtype is installed)
  - `Mod+J`/`Mod+L` focus columns (`Shift` moves columns); `Mod+I`/`Mod+K` focus workspaces (`Shift` moves column to workspace, `Ctrl` moves workspace)
  - `Mod+M` toggles column widths (`0.5`, `1.0`), `Mod+Shift+M` fullscreen, `Mod+C` center column, `Mod+W` tabbed column, `Mod+Minus`/`Mod+Equal` resize `-10%`/`+10%`
  - `Mod+1..9` focus numbered workspaces (`Shift` moves column)
  - `Mod+Left/Down/Up/Right` monitor focus (`Shift` moves column, `Ctrl` moves workspace)
  - `XF86Audio*` (`wpctl` / `playerctl`), `XF86MonBrightness*` (`brightnessctl`), `Print` / `XF86Launch1` screenshots saved to `~/Pictures/Screenshots/`
  - `Alt+Tab` / `Alt+Shift+Tab` recent windows on current output (overrides Super+Tab)
- **Visual and window rules**:
  - `prefer-no-csd`, `animations { off }`, `hotkey-overlay { skip-at-startup }`, `gestures { hot-corners { off } }`
  - `layout`: `always-center-single-column`, `gaps 10`, `default-column-width { proportion 0.5 }`, `preset-column-widths { proportion 0.5; proportion 1.0 }`, Zenburn-toned focus ring (`#7F9F7F` active, `#3F3F3F` inactive, `#CC9393` urgent)
  - Window rules: `com.mitchellh.ghostty` opens maximized; inactive windows `opacity 0.9`; calculators, Nautilus, portals, Zen PiP, and Zoom open floating
  - `environment { XDG_CURRENT_DESKTOP "niri" }`
  - Startup processes: `spawn-at-startup "bash" "-c" "wl-paste --watch cliphist store &"` and `spawn-at-startup "mako"`

### 2. Fuzzel, Mako, and Swaylock

- **`${XDG_CONFIG_HOME:-$HOME/.config}/fuzzel/fuzzel.ini`**:
  ```ini
  [colors]
  background=3f3f3fdd
  text=dcdcccff
  prompt=dfaf8fff
  placeholder=7f9f7fff
  input=dcdcccff
  match=8cd0d3ff
  selection=8cd0d3ff
  selection-text=1f2b2bff
  selection-match=294f32ff
  counter=7f9f7fff
  border=8cd0d3ff
  ```
- **`${XDG_CONFIG_HOME:-$HOME/.config}/mako/config`**:
  ```ini
  sort=-time
  layer=overlay
  background-color=#3f3f3f
  width=300
  height=110
  border-size=2
  border-color=#8cd0d3
  border-radius=15
  icons=0
  max-icon-size=64
  default-timeout=5000
  ignore-timeout=1
  font=monospace 10

  [urgency=low]
  border-color=#7f9f7f

  [urgency=normal]
  border-color=#dfaf8f

  [urgency=high]
  border-color=#cc9393
  default-timeout=0
  ```
- **`${XDG_CONFIG_HOME:-$HOME/.config}/swaylock/config`**:
  ```ini
  color=3f3f3f
  inside-color=3f3f3fcc
  ring-color=dca3a3
  line-color=3f3f3f
  key-hl-color=8cd0d3
  bs-hl-color=cc9393
  separator-color=00000000
  inside-ver-color=3f3f3fcc
  ring-ver-color=7f9f7f
  inside-wrong-color=3f3f3fcc
  ring-wrong-color=dca3a3
  inside-clear-color=3f3f3fcc
  ring-clear-color=dfaf8f
  text-color=dcdccc
  text-ver-color=dcdccc
  text-wrong-color=cc9393
  text-clear-color=dcdccc
  text-caps-lock-color=f0dfaf
  ```

### 3. Session environment, GTK, Fonts, and Default Apps

- **`${XDG_CONFIG_HOME:-$HOME/.config}/environment.d/wayland.conf`**:
  ```ini
  QT_QPA_PLATFORM=wayland
  ELECTRON_OZONE_PLATFORM_HINT=auto
  QT_QPA_PLATFORMTHEME=gtk3
  QT_QPA_PLATFORMTHEME_QT6=gtk3
  TERMINAL=ghostty
  ```
- **GTK 3 & 4** (`gtk-3.0/settings.ini` and `gtk-4.0/settings.ini`): light theme (`gtk-application-prefer-dark-theme=false`), `gtk-theme-name=Breeze`, `gtk-icon-theme-name=breeze`, `gtk-cursor-theme-name=breeze_cursors`, `gtk-enable-animations=false`, `gtk-font-name=JetBrains Mono, 10` (mirror in `xsettingsd/xsettingsd.conf` for XWayland apps if needed).
- **Fontconfig** (`${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/fonts.conf`): include `<dir>~/.local/share/fonts</dir>` plus synthetic oblique and synthetic bold rules for fonts lacking italic/bold weights, then run `fc-cache -f`.
- **Default apps** (`${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list`): map `x-scheme-handler/http`, `x-scheme-handler/https`, `text/html` to `zen.desktop` (when Zen Browser is installed) and mailto handlers to Thunderbird if installed.
- **Audio services**: enable user units `pipewire.socket`, `pipewire-pulse.socket`, and `wireplumber.service`.

## Verify

- `niri validate` exits `0` against `~/.config/niri/config.kdl`.
- `fc-match "JetBrains Mono"` resolves JetBrains Mono.
- `systemctl --user is-enabled pipewire.socket pipewire-pulse.socket wireplumber.service` reports `enabled`.
