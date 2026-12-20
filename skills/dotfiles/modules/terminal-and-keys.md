# Terminal Stack and 3-Layer Keybindings

## Platform scope

GUI workstations on Linux and macOS. `keyd` is Linux-only; macOS uses Karabiner-Elements or keyboard firmware for the same modifier layer.

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `herdr`, `fzf`, and `jq`.
- [`shell.md`](shell.md) for `xterm-direct` Emacs TTY support and `mise` shims on `PATH`.
- [`../templates/themes/modus-operandi-tinted.md`](../templates/themes/modus-operandi-tinted.md) for the shared light palette.

## Install

Ask before installing packages:
- **Ghostty**: Arch `pacman -S ghostty`; macOS `brew install --cask ghostty`; Debian/Ubuntu/Fedora via official packages.
- **Herdr**: `github:ogulcancelik/herdr` via `mise`.
- **Fonts**: JetBrains Mono + JetBrains Mono Nerd Font (Linux: [`desktop-wayland.md`](desktop-wayland.md); macOS: `brew install --cask font-jetbrains-mono font-jetbrains-mono-nerd-font`).
- **Keyboard remapping**:
  - **Linux**: `keyd` (`pacman -S keyd` or distro package).
  - **macOS**: Karabiner-Elements (`brew install --cask karabiner-elements`) or keyboard firmware.
  - **ZSA Voyager**: [`zsa-voyager.md`](zsa-voyager.md).

## Configure & adapt

### 1. Keyboard modifier remapping

- **Linux (`keyd`)**: ask before writing `/etc/keyd/default.conf` or enabling `keyd.service`. Inspect keyboard IDs with `sudo keyd monitor` and scope `[ids]` to the built-in keyboard (or exclude external programmable boards like a ZSA Voyager so keys are not double-remapped):
  ```ini
  [ids]
  *

  [main]
  capslock = overload(control, esc)
  rightalt = layer(hyper)
  rightshift = rightshift

  [hyper:C-A-M]
  ```
  Enable with `sudo systemctl enable --now keyd.service`.
- **macOS**: map Caps Lock to Left Control (hold) / Escape (tap), and Right Option to Left Control + Left Option + Left Command (`ctrl+alt+super`).

### 2. Ghostty

Install [`../templates/ghostty/config`](../templates/ghostty/config) to `${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/config` (on macOS, confirm whether Ghostty loads XDG config or `~/Library/Application Support/com.mitchellh.ghostty/config`), then adapt:
- Replace `<herdr-path>` with the host's resolved `herdr` path (`$HOME/.local/share/mise/shims/herdr` when managed by `mise`, or `command -v herdr`).
- On macOS, optionally add `super+c=copy_to_clipboard` and `super+v=paste_from_clipboard` if needed alongside `shift+insert`.

### 3. Herdr

- Install [`../templates/herdr/config.toml`](../templates/herdr/config.toml) to `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/config.toml`, updating `default_shell` if the host's login shell is not `/bin/bash`.
- Install [`../templates/herdr/tui-launcher.sh`](../templates/herdr/tui-launcher.sh) to `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/tui-launcher.sh` and `chmod +x` it.
- Install Herdr plugins (ask before network installs; check `herdr plugin --help` for the exact subcommand):
  - `persiyanov/herdr-reviewr` (bound to `H-r`)
  - `devashish2203/herdr-worktrunk`

## Verify

- `ghostty +validate-config` exits `0`.
- `herdr --version` succeeds, `${XDG_CONFIG_HOME:-$HOME/.config}/herdr/config.toml` is valid TOML, and `tui-launcher.sh` passes `sh -n` and is executable.
- On Linux with `keyd`: `sudo keyd check` passes and `systemctl is-active keyd.service` reports `active`.
