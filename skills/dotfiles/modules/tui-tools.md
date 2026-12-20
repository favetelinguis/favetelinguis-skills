# TUI System and Infrastructure Tools

## Platform scope

- **`k9s` and `btop`**: any OS (Linux, macOS, WSL).
- **`wiremix` (PipeWire audio), `netpala` (Wi-Fi), `bluetui` (Bluetooth)**: Linux only.

All TUI tools align with the terminal-first approach and the Modus Operandi Tinted light theme ([`../templates/themes/modus-operandi-tinted.md`](../templates/themes/modus-operandi-tinted.md)), and are launched via Herdr's `tui-launcher.sh` when Herdr is installed.

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `k9s` and `btop`.

## Install

Ask before installing packages:
- **`k9s`**: via `mise` (see [`packages-and-mise.md`](packages-and-mise.md)).
- **`btop`**: OS package manager (`pacman -S btop`, `brew install btop`, `apt install btop`, `dnf install btop`).
- **Linux TUIs**:
  - Arch Linux: `sudo pacman -S wiremix bluetui` and `yay -S netpala` (AUR).
  - Other Linux distros: install via Cargo (`cargo install wiremix bluetui netpala`) or distro packages where available.

## Configure & adapt

### 1. `k9s`

Config directory: `${XDG_CONFIG_HOME:-$HOME/.config}/k9s` (on macOS, `k9s` defaults to `~/Library/Application Support/k9s` unless `K9S_CONFIG_DIR` or `XDG_CONFIG_HOME` is set; check `k9s info` to confirm the active config path on the host).

- Copy [`../templates/themes/k9s-skin.yaml`](../templates/themes/k9s-skin.yaml) to `<k9s-config-dir>/skins/modus-operandi-tinted.yaml`.
- Write `<k9s-config-dir>/config.yaml` with `ui.skin: modus-operandi-tinted` and resolve `screenDumpDir` dynamically to `${XDG_DATA_HOME:-$HOME/.local/share}/k9s/screen-dumps`:
  ```yaml
  k9s:
    liveViewAutoRefresh: false
    screenDumpDir: <resolved-xdg-data-home>/k9s/screen-dumps
    refreshRate: 2
    apiServerTimeout: 2m0s
    maxConnRetry: 5
    readOnly: false
    noExitOnCtrlC: false
    portForwardAddress: localhost
    ui:
      skin: modus-operandi-tinted
      enableMouse: false
      headless: false
      logoless: false
      crumbsless: false
      splashless: false
      reactive: false
      noIcons: false
      invert: false
      defaultsToFullScreen: false
      useFullGVRTitle: false
    shellPod:
      image: busybox:1.37.0
      namespace: default
      limits:
        cpu: 100m
        memory: 100Mi
    logger:
      tail: 100
      buffer: 5000
      sinceSeconds: -1
      textWrap: false
      disableAutoscroll: false
      columnLock: false
      showTime: false
    thresholds:
      cpu:
        critical: 90
        warn: 70
      memory:
        critical: 90
        warn: 70
  ```
- Write `<k9s-config-dir>/aliases.yaml`:
  ```yaml
  aliases:
    dp: deployments
    sec: v1/secrets
    jo: jobs
    cr: clusterroles
    crb: clusterrolebindings
    ro: roles
    rb: rolebindings
    np: networkpolicies
  ```

### 2. `btop`

Config directory: `${XDG_CONFIG_HOME:-$HOME/.config}/btop`.
- Copy [`../templates/themes/btop.theme`](../templates/themes/btop.theme) to `<btop-config-dir>/themes/modus-operandi-tinted.theme`.
- Ensure `<btop-config-dir>/btop.conf` sets (merge if a file already exists):
  ```ini
  color_theme = "modus-operandi-tinted"
  theme_background = true
  truecolor = true
  rounded_corners = true
  terminal_sync = true
  graph_symbol = "braille"
  shown_boxes = "cpu mem net proc"
  update_ms = 2000
  proc_sorting = "cpu lazy"
  ```

### 3. `wiremix` (Linux PipeWire)

Write `${XDG_CONFIG_HOME:-$HOME/.config}/wiremix/config.toml`:

```toml
theme = "modus-operandi-tinted"

[themes.modus-operandi-tinted]
default_device = { fg = "#006800", add_modifier = "BOLD" }
default_stream = { fg = "#006800", add_modifier = "BOLD" }
selector = { fg = "#0031a9", add_modifier = "BOLD" }
tab = { fg = "#595959" }
tab_selected = { fg = "#0031a9", add_modifier = "BOLD" }
tab_marker = { fg = "#005e8b", add_modifier = "BOLD" }
list_more = { fg = "#595959" }
node_title = { fg = "#000000" }
node_target = { fg = "#193668" }
volume = { fg = "#000000" }
volume_empty = { fg = "#c2bcb5" }
volume_filled = { fg = "#0031a9" }
meter_inactive = { fg = "#dfd5cf" }
meter_active = { fg = "#006800" }
meter_overload = { fg = "#a60000" }
meter_center_inactive = { fg = "#9f9690" }
meter_center_active = { fg = "#00663f" }
config_device = { fg = "#000000" }
config_profile = { fg = "#193668" }
dropdown_icon = { fg = "#005e8b" }
dropdown_border = { fg = "#9f9690" }
dropdown_item = { fg = "#000000", bg = "#efe9dd" }
dropdown_selected = { fg = "#000000", bg = "#c9b9b0", add_modifier = "BOLD" }
dropdown_more = { fg = "#595959", bg = "#efe9dd" }
help_border = { fg = "#9f9690" }
help_item = { fg = "#000000", bg = "#efe9dd" }
help_more = { fg = "#595959", bg = "#efe9dd" }
```

### 4. `netpala` (Linux Wi-Fi)

Write `${XDG_CONFIG_HOME:-$HOME/.config}/netpala/config.toml`:

```toml
[keybindings]
  [keybindings.up]
    keys = ["k", "up"]
    help = "Up"
  [keybindings.down]
    keys = ["j", "down"]
    help = "Down"
  [keybindings.next_pane]
    keys = ["tab"]
    help = "Next"
  [keybindings.prev_pane]
    keys = ["shift+tab"]
    help = "Prev"
  [keybindings.select]
    keys = ["enter", " "]
    help = "Dis/Connect"
  [keybindings.remove]
    keys = ["backspace", "delete"]
    help = "Remove"
  [keybindings.scan]
    keys = ["s"]
    help = "Scan"
  [keybindings.quit]
    keys = ["q", "ctrl+c", "ctrl+q", "ctrl+w"]
    help = "Quit"
  [keybindings.cancel]
    keys = ["esc"]
    help = "Cancel"

[colors]
  primary = "#005e8b"
  active = "#006800"
  active_text = "#000000"
  selection_bg = "#c9b9b0"
  inactive = "#9f9690"
  error = "#a60000"
  error_text = "#a60000"
  help_text = "#595959"
```

### 5. `bluetui` (Linux Bluetooth)

No custom config required; ensure `bluetooth.service` is enabled if managing Bluetooth on Linux.

## Verify

- `command -v` resolves every selected tool (`k9s`, `btop`, and on Linux `wiremix`, `netpala`, `bluetui`).
- `k9s info` confirms the active skin is `modus-operandi-tinted`.
- `btop` theme file exists at `<btop-config-dir>/themes/modus-operandi-tinted.theme`.
