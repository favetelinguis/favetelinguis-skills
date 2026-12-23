# Dev Skills and Beads Workflow

## Platform scope

Any OS (Linux, macOS, WSL, headless servers).

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `mise`, `beads_rust`, and `beads_viewer`.
- [`git-and-worktrees.md`](git-and-worktrees.md) for `git`, `gh`, and `wt` (used by `wt-review`).

## Overview

The preferred engineering workflow centers on **Matt Pocock's engineering and productivity skills** (`grill-with-docs` -> `to-spec` -> `to-tickets` -> `implement` / `tdd` -> `code-review` -> `retro`) combined with personal skills from `favetelinguis-skills`, backed by **`beads_rust` (`br`)** for issue tracking and **`beads_viewer` (`bv`)** for browsing Beads databases in the terminal.

## Install

### 1. Clone and link `favetelinguis-skills`

Ask the user where they keep repositories (default `$HOME/repos` if they have no preference). If `favetelinguis-skills` is already checked out, reuse that checkout instead of cloning a second copy.

```sh
git clone --recurse-submodules git@github.com:favetelinguis/favetelinguis-skills.git <repos-dir>/favetelinguis-skills
cd <repos-dir>/favetelinguis-skills
./link-skills.sh
```

Fall back to HTTPS (`https://github.com/favetelinguis/favetelinguis-skills.git`) if SSH keys are not provisioned yet on the host.

`./link-skills.sh` reads `skills.conf` and:
- Symlinks every selected Matt skill (`vendor/matt`) and personal skill (`skills/*`) into `~/.agents/skills/`.
- Symlinks personal scripts (including `scripts/wt-review`) into `~/.local/bin/`.

### 2. Install Beads (`br`) and Beads Viewer (`bv`)

Ensure both entries are in `${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml` and installed via `mise install`:

```toml
"github:Dicklesworthstone/beads_rust" = "latest"
"github:Dicklesworthstone/beads_viewer" = "latest"
```

## Configure & adapt

- **PATH**: ensure `$HOME/.local/bin` is on `PATH` (see [`shell.md`](shell.md)) so `wt-review` resolves.
- **Beads Viewer light theme**: create `${XDG_CONFIG_HOME:-$HOME/.config}/bv/config.yaml` with `theme: light` so `bv` never falls back to its dark Dracula palette inside terminal multiplexers where background auto-detection fails:

  ```yaml
  theme: light
  ```

- **Beads Viewer `$EDITOR` shim for `emacsclient`**: `bv`'s `terminalEditorExecutables` allowlist accepts `emacs` but not `emacsclient` or `env`, so pressing `O` fails with `no live JSONL text source; use a terminal $EDITOR for a verified live issue`. Create an executable shim at `~/.local/share/bv-editor/emacs` (outside global `PATH` so it does not shadow real `emacs`):

  ```sh
  #!/usr/bin/env sh
  exec env TERM=xterm-direct emacsclient -t "$@"
  ```

  and `chmod +x ~/.local/share/bv-editor/emacs`. In `~/.emacs.d/init.el`, `bv-edit-*.md` temp drafts open in `view-mode` by default so reading and `C-s` searching are read-only; press `C-x C-q` when you want to edit and save back via `br update`.
- **Herdr TUI launcher integration**: when [`terminal-and-keys.md`](terminal-and-keys.md) is installed, `bv` is automatically included in Herdr's `tui-launcher.sh` (`Hyper+Space` -> `beads viewer`) with `NO_COLOR=1` and (when `~/.local/share/bv-editor/emacs` exists) `PATH="$HOME/.local/share/bv-editor:$PATH" EDITOR=emacs bv`. Combined with `theme: light`, `NO_COLOR=1` strips the hardcoded bright Dracula colors from `bv`'s `?` help overlay (rendered via the theme renderer) to clean monochrome while keeping readable light-mode contrast on `#fbf7f0`.
- **Submodule hygiene**: if the repo was cloned without `--recurse-submodules`, run `git submodule update --init --recursive` before `./link-skills.sh`.

## Verify

- `./link-skills.sh` exits `0` with no conflict errors.
- Symlinks inside `~/.agents/skills/` resolve to existing directories (spot-check `code-review`, `tdd`, `dotfiles`, `goal`).
- `command -v wt-review br bv` resolves all three binaries.
- `br --version` and `bv --version` succeed.
- `${XDG_CONFIG_HOME:-$HOME/.config}/bv/config.yaml` contains `theme: light`.
- `~/.local/share/bv-editor/emacs` is executable (`test -x ~/.local/share/bv-editor/emacs`) and passes `sh -n`.
