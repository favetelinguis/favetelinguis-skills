# Voice Dictation (Voxtype)

## Platform scope

Linux Wayland desktops (uses `wl-copy` paste mode and integrates with Niri keybindings and Ghostty's `shift+insert` paste key).

## Dependencies

- [`desktop-wayland.md`](desktop-wayland.md) for `wl-clipboard` (`wl-copy`), `wtype`, and Niri triggers (`Mod+H` toggle, `Mod+Shift+H` cancel).
- [`terminal-and-keys.md`](terminal-and-keys.md) for Ghostty's `shift+insert=paste_from_clipboard` binding.

## Install

Ask before installing packages or downloading models:
- **Arch Linux (AUR)**: `yay -S voxtype-bin`
- **Other Linux distros**: install from the official Voxtype release binaries or build from source per `https://voxtype.io/docs/USER_MANUAL`.

## Configure & adapt

### 1. Configuration (`~/.config/voxtype/config.toml`)

Write `${XDG_CONFIG_HOME:-$HOME/.config}/voxtype/config.toml`. Do not include a `[text.replacements]` dictionary (users can add personal replacements on their own over time):

```toml
# Voxtype configuration for English terminal dictation (Ghostty + Herdr + Emacs + pi)
engine = "parakeet"

[parakeet]
model = "parakeet-ultra-Q8_0.gguf"
# "auto" uses hardware acceleration when supported and falls back to CPU.
gguf_backend = "auto"

[hotkey]
# Triggered by compositor keybinds (for example Niri Mod+H toggle, Mod+Shift+H cancel).
# Set enabled = true only if the host compositor does not bind voxtype directly.
enabled = false

[output]
# Copy via wl-copy and paste to avoid XKB layout mismatches and accidental Emacs chords.
mode = "paste"
paste_keys = "auto"
paste_keys_terminal = "shift+insert"
restore_clipboard = true
fallback_to_clipboard = true

[output.notification]
on_recording_start = false
on_recording_stop = false
on_transcription = false
on_no_speech = true

[text]
language = "en"
filter_filler_words = true
collapse_restarts = true
repair_sentence_breaks = true
format_numbers = true
spoken_punctuation = false
```

### 2. Model download and systemd user service

- Ask before downloading the `parakeet-ultra-Q8_0.gguf` model (~707 MB into `${XDG_DATA_HOME:-$HOME/.local/share}/voxtype/models/`); use Voxtype's built-in setup/download command (`voxtype setup --help` to confirm the exact subcommand for the installed version).
- Ask before enabling the background daemon:
  ```sh
  systemctl --user enable --now voxtype.service
  ```

### 3. Herdr TUI launcher integration

When [`terminal-and-keys.md`](terminal-and-keys.md) is installed, `voxtype` is included in Herdr's `tui-launcher.sh` (`Hyper+Space` -> `voxtype`, running `voxtype configure`) so you can open the interactive configuration TUI in a focused tab from any workspace.

## Verify

- `voxtype --version` succeeds.
- `${XDG_DATA_HOME:-$HOME/.local/share}/voxtype/models/parakeet-ultra-Q8_0.gguf` exists.
- `systemctl --user is-active voxtype.service` reports `active`.
