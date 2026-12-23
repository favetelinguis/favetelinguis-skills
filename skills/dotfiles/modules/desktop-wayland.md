# Linux Wayland Desktop (Niri)

## Platform scope

Linux Wayland desktops only. Skip this module on macOS, X11-only, or headless hosts (on macOS, see [`terminal-and-keys.md`](terminal-and-keys.md) for replicating the 3-layer keybinding model).

## Dependencies

- [`terminal-and-keys.md`](terminal-and-keys.md) for Ghostty, Herdr, and the 3-layer keybinding contract.
- [`apps-and-ide.md`](apps-and-ide.md) (optional) for Zen Browser as default web handler.
- [`dictation-voxtype.md`](dictation-voxtype.md) (optional) for `Mod+H` / `Mod+Shift+H` voice dictation bindings.

## Install

Ask before installing packages. Arch Linux package names are listed below; map to equivalent packages on Fedora/Debian/Ubuntu.

- **Compositor and Wayland stack**: `niri`, `fuzzel`, `mako`, `swaylock`, `swayidle`, `brightnessctl`, `batsignal`, `wl-clipboard`, `cliphist`, `wtype`, `libnotify`, `xwayland-satellite`, `xdg-desktop-portal-gnome`, `xdg-utils`, `wayland-protocols`
- **Fonts**: `ttf-jetbrains-mono`, `ttf-jetbrains-mono-nerd`
- **Audio (PipeWire)**: `pipewire`, `pipewire-alsa`, `pipewire-jack`, `pipewire-pulse`, `wireplumber`, `gst-plugin-pipewire`
- **Mail (optional)**: `thunderbird`

## Configure & adapt

### 1. Niri (`~/.config/niri/config.kdl`)

Niri owns **Layer 1 (`Mod` / `Super`)** of the 3-layer keybinding model: right-hand inverted-T (`I`/`J`/`K`/`L`) for columns and workspaces, keeping `Hyper` (Herdr) and `Ctrl`/`Meta` (Emacs) collision-free.

Install [`../templates/niri/config.kdl`](../templates/niri/config.kdl) to `${XDG_CONFIG_HOME:-$HOME/.config}/niri/config.kdl` (back up any existing differing file first), then adapt only the host-specific parts:
- **Monitor outputs**: never copy another host's `output` block. On a fresh machine, leave `output` unset (Niri auto-configures outputs) or run `niri msg outputs` inside a live session and add host-specific `output "<name>" { ... }` blocks with the user.
- **Clipboard history**: `Mod+Y` opens `cliphist list` in `fuzzel --dmenu` (with `--with-nth='{2..}'` to hide the numeric `cliphist` ID while still passing the full line to `cliphist decode`) and copies the selection via `wl-copy` (backed by `wl-paste --watch cliphist store`). On Ubuntu, `wl-clipboard` and `fuzzel` come from `apt`; install `cliphist` via `apt` (24.10+) or its Go binary/release. Note: `--with-nth` range syntax (`{2..}`) requires `fuzzel >= 1.12`; use `--with-nth=2` on older packages.
- **Keyboard layout**: defaults to `layout "us,se"` with `options "grp:shifts_toggle"`; ask the user if the host needs a different layout.
- **Layout-switch notifications (`nirinotify`)**: Niri does not emit desktop notifications on layout changes. Build and install `favetelinguis/niri_notifications` (`make install` to `/usr/local/bin/nirinotify`; requires `systemd` headers/libs) and keep `spawn-at-startup "nirinotify"` in `config.kdl` so it inherits `NIRI_SOCKET` and sends D-Bus notifications to `mako`. Remove that startup line if `nirinotify` is not installed.
- **Low-battery notifications (`batsignal`)**: `spawn-at-startup "batsignal" "-i" "-w" "25" "-c" "15"` sends desktop notifications via `libnotify` to `mako` (normal urgency warning at 25%, critical persistent alert at 15%). `-i` ignores missing-battery errors on desktop hosts. On Debian/Ubuntu or Fedora where `batsignal` is not in default repos, build from source (`electrickite/batsignal`) or remove that startup line.
- **Voxtype bindings**: keep `Mod+H` / `Mod+Shift+H` when [`dictation-voxtype.md`](dictation-voxtype.md) is in scope, or omit them if Voxtype is not installed.
- **Screenshots directory**: ensure `~/Pictures/Screenshots` exists (`mkdir -p ~/Pictures/Screenshots`).

### 2. Fuzzel, Mako, and Swaylock

- **`${XDG_CONFIG_HOME:-$HOME/.config}/fuzzel/fuzzel.ini`**:
  ```ini
  [main]
  font=JetBrains Mono:size=12
  dpi-aware=no
  prompt="> "
  width=60
  lines=12
  horizontal-pad=20
  vertical-pad=12
  inner-pad=8
  match-counter=yes

  [border]
  width=2
  radius=8
  selection-radius=4

  [colors]
  background=fbf7f0f2
  text=000000ff
  prompt=193668ff
  placeholder=9f9690ff
  input=000000ff
  match=0031a9ff
  selection=dfd5cfff
  selection-text=000000ff
  selection-match=0031a9ff
  counter=595959ff
  border=193668ff
  ```
- **`${XDG_CONFIG_HOME:-$HOME/.config}/mako/config`**:
  ```ini
  sort=-time
  layer=overlay
  background-color=#fbf7f0
  text-color=#000000
  width=300
  height=110
  border-size=2
  border-color=#193668
  border-radius=15
  icons=0
  max-icon-size=64
  default-timeout=10000
  ignore-timeout=1
  font=monospace 10

  [urgency=low]
  border-color=#c2bcb5

  [urgency=normal]
  border-color=#884900

  [urgency=high]
  border-color=#a60000
  default-timeout=0
  ```
- **`${XDG_CONFIG_HOME:-$HOME/.config}/swaylock/config`**:
  ```ini
  color=efe9dd
  inside-color=fbf7f0e6
  ring-color=193668
  line-color=c2bcb5
  key-hl-color=0031a9
  bs-hl-color=a60000
  separator-color=00000000
  inside-ver-color=fbf7f0e6
  ring-ver-color=006800
  inside-wrong-color=fbf7f0e6
  ring-wrong-color=a60000
  inside-clear-color=fbf7f0e6
  ring-clear-color=884900
  text-color=000000
  text-ver-color=006800
  text-wrong-color=a60000
  text-clear-color=884900
  text-caps-lock-color=6f5500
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
- **GTK 3 & 4** (`${XDG_CONFIG_HOME:-$HOME/.config}/gtk-3.0/settings.ini` and `gtk-4.0/settings.ini`):
  ```ini
  [Settings]
  gtk-application-prefer-dark-theme=false
  gtk-cursor-blink=true
  gtk-cursor-blink-time=1000
  gtk-cursor-theme-name=breeze_cursors
  gtk-cursor-theme-size=24
  gtk-decoration-layout=icon:minimize,maximize,close
  gtk-enable-animations=false
  gtk-font-name=JetBrains Mono, 10
  gtk-icon-theme-name=breeze
  gtk-primary-button-warps-slider=true
  gtk-sound-theme-name=ocean
  gtk-theme-name=Breeze
  ```
- **Desktop color-scheme portal hint** (for browsers, Electron, and Qt apps):
  ```bash
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-light'
  ```
- **XWayland GTK settings** (`${XDG_CONFIG_HOME:-$HOME/.config}/xsettingsd/xsettingsd.conf`, optional):
  ```ini
  Gtk/EnableAnimations 0
  Gtk/DecorationLayout "icon:minimize,maximize,close"
  Net/ThemeName "Breeze"
  Gtk/PrimaryButtonWarpsSlider 1
  Gtk/CursorThemeSize 24
  Gtk/CursorThemeName "breeze_cursors"
  Net/SoundThemeName "ocean"
  Net/IconThemeName "breeze"
  Gtk/FontName "JetBrains Mono, 10"
  ```
- **Fontconfig**: install [`../templates/fontconfig/fonts.conf`](../templates/fontconfig/fonts.conf) to `${XDG_CONFIG_HOME:-$HOME/.config}/fontconfig/fonts.conf`, then run `fc-cache -f`.
- **Default apps** (`${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list`): map `x-scheme-handler/http`, `x-scheme-handler/https`, `text/html` to `zen.desktop` (when Zen Browser is installed) and mailto handlers to Thunderbird if installed.
- **Audio services**: enable user units `pipewire.socket`, `pipewire-pulse.socket`, and `wireplumber.service`.

## Verify

- `niri validate` exits `0` against `~/.config/niri/config.kdl`.
- `brightnessctl --list` sees a backlight device on laptops (used by Niri brightness keybindings).
- `fc-match "JetBrains Mono"` resolves JetBrains Mono.
- `systemctl --user is-enabled pipewire.socket pipewire-pulse.socket wireplumber.service` reports `enabled`.
