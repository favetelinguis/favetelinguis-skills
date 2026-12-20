---
name: dotfiles
description: System-agnostic guide to reproduce one, several, or all personal tools, configs, and workflows on any machine.
disable-model-invocation: true
---

# Personal System Setup

Reproduce any single tool, subset of tools, or full personal setup on any host (Linux, macOS, headless, or restricted workstation) by adapting intent and portable configs to the target machine rather than blindly copying host-specific files.

## Design Philosophy

Carry these four preferences across every tool and OS whenever the target platform allows:

1. **Terminal-first (CLI and TUI)**: prefer CLI tools and TUIs running inside Ghostty and Herdr over standalone GUI apps. Launch daily TUIs (`btop`, `k9s`, `bv`, `wiremix`, `netpala`, `bluetui`) and Emacs views (`dired`, `magit`, `pass`, `org-agenda`, `denote-journal`) from Herdr's `tui-launcher.sh`.
2. **3-layer harmonized keybindings**: keep OS/window management, terminal multiplexing, and editing on non-overlapping modifiers that mirror one another's spatial and structural logic:
   - **Layer 1, OS / WM (`Super` / `Mod`, Niri)**: right-hand inverted-T (`I`/`J`/`K`/`L`) for columns and workspaces (`Shift` moves, `Ctrl` reorders workspaces), `Mod+M` column width, `Mod+Shift+M` fullscreen, `Mod+Space` app launcher, `Mod+H` dictation.
   - **Layer 2, Multiplexer (`Hyper` = Right Alt = `Ctrl+Alt+Super` -> Ghostty -> Herdr `Ctrl-T` prefix)**: left-hand inverted-T (`E`/`S`/`D`/`F`) for workspaces and tabs (`Shift` reorders), `H-o`/`H-O` pane cycle/rotate, `H-1..7` tabs, `H-space` TUI launcher, `H-r` reviewr, and **Emacs-style `H-x` leader chords** (`H-x 2`/`3` splits, `H-x t 2`/`0`/`r` tabs, `H-x 5 2`/`0`/`r` workspaces, `H-x b` picker, `H-x x` goto, `C-g`/`Esc` cancel).
   - **Layer 3, Editor (`Ctrl` / `Meta` in Emacs, Caps Lock = `Ctrl`/`Esc`)**: `M-j`/`M-l` buffer flip, `M-o`/`M-O` window switch, standard `C-x` structural chords mirrored by Herdr's `H-x`, and `C-c` personal prefix (`a` agenda, `j` zoxide, `n` Denote notes, `o` ffap, `i` IntelliJ).
   - On platforms without Niri or `keyd` (for example macOS or another Linux WM), replicate this same 3-layer separation and modifier ownership as closely as the host permits.
3. **Unified light theme**: **Modus Operandi Tinted** across every configurable surface (terminal, multiplexer, editor, shell `LS_COLORS`, fzf, TUIs, `pi` light theme, GTK light theme). Use [`templates/themes/modus-operandi-tinted.md`](templates/themes/modus-operandi-tinted.md) as the single palette reference when theming any tool or substitute.
4. **Preferred web browser**: **Zen Browser** (see [`modules/apps-and-ide.md`](modules/apps-and-ide.md)).

## Workflow

Follow these steps in order. Do not skip probing or user scope confirmation.

### 1. Probe the target host

Inspect the machine before proposing or changing anything:
- OS, distro, and architecture (`uname -a`, `/etc/os-release` if Linux)
- Available package managers (`pacman`/`yay`, `brew`, `apt`, `dnf`, `mise`, `cargo`)
- Display server and session (`wayland`, `x11`, macOS GUI, or headless/SSH)
- Active login shell (`$SHELL`), `$HOME`, `XDG_CONFIG_HOME`, `XDG_DATA_HOME`
- Already-installed tools and existing config files relevant to the request

### 2. Agree on scope with the user

There is no fixed setup or preset profile.
- If the user named specific tools or categories in their prompt, confirm that list plus any module dependencies before proceeding.
- Otherwise, summarize what fits the probed host using the Module Catalog below and ask the user which tools or categories they want to set up.
- Flag any OS-incompatible modules (for example Wayland or Arch modules on macOS) and suggest cross-OS substitutes where available.

### 3. Obey universal invariants

Apply these rules across every module:
- **Zero hardcoded local paths**: derive `$HOME`, XDG directories, shell paths, and tool binaries dynamically (`command -v`, `mise which`, `$HOME`). Never copy another machine's `/home/<user>` path into any config.
- **Inspect, merge, and back up**: compare destinations before writing. Treat symlinks, non-regular files, and symlinked config directories as conflicts and ask the user how to resolve them. Back up differing regular files with metadata into a uniquely named directory under `$HOME` before replacing. Merge into shared files (shell rc, `.gitconfig`, `settings.json`, `mcp.json`) rather than overwriting unrelated host entries.
- **Consent gates**: ask before installing OS packages, enabling root/systemd services, downloading large models, or overwriting conflicting files.
- **Secrets and identity boundary**: never embed credentials, API keys, private keys, or personal name/email in configs. Ask for missing identity fields (such as Git `user.name` and `user.email`) when needed, and collect manual auth steps for the final summary.

### 4. Load only the modules in scope

Read only the `modules/*.md` files required for the agreed tools and their listed dependencies.

| Module | Covers | Platform | Depends on |
|---|---|---|---|
| [`modules/packages-and-mise.md`](modules/packages-and-mise.md) | `mise`, language toolchains, CLI tools, OS package equivalents | Any OS | None |
| [`modules/shell.md`](modules/shell.md) | Shell-agnostic PATH, PS1 prompt, `LS_COLORS`, Emacs env, tool hooks (`bash`/`zsh`/`fish`/`sh`) | Any OS | `packages-and-mise` (optional tools) |
| [`modules/git-and-worktrees.md`](modules/git-and-worktrees.md) | `git` (prompted identity), `gh`, `worktrunk` (`wt`) | Any OS | `packages-and-mise` |
| [`modules/dev-skills.md`](modules/dev-skills.md) | Matt Pocock's skills + `favetelinguis-skills`, `wt-review`, `beads_rust` (`br`), `beads_viewer` (`bv`) | Any OS | `packages-and-mise`, `git-and-worktrees` |
| [`modules/terminal-and-keys.md`](modules/terminal-and-keys.md) | Ghostty, Herdr (+ plugins & `tui-launcher.sh` with `bv`), 3-layer Hyper keybinds (`keyd` / macOS) | GUI (Linux / macOS) | `packages-and-mise`, `shell` |
| [`modules/zsa-voyager.md`](modules/zsa-voyager.md) | ZSA Voyager keyboard firmware (Oryx + custom QMK via `favetelinguis/voyager-keymap` + `zapp`) | Linux / macOS (USB) | `git-and-worktrees`, `terminal-and-keys` |
| [`modules/emacs.md`](modules/emacs.md) | Emacs 31 + Elpaca safe install, daemon/client setup | Any OS | `shell` (optional wiring) |
| [`modules/apps-and-ide.md`](modules/apps-and-ide.md) | Zen Browser, JetBrains Toolbox, IdeaVim | GUI (Linux / macOS) | None |
| [`modules/agents.md`](modules/agents.md) | `pi` coding agent (`AGENTS.md`, `settings.json`, `mcp.json`) | Any OS | `packages-and-mise` |
| [`modules/tui-tools.md`](modules/tui-tools.md) | `k9s`, `btop` (any OS); `wiremix`, `netpala`, `bluetui` (Linux) | Any OS / Linux | `packages-and-mise` |
| [`modules/desktop-wayland.md`](modules/desktop-wayland.md) | Niri, `fuzzel`, `mako`, `swaylock`, fonts, GTK, `environment.d`, `mimeapps`, PipeWire | Linux Wayland | `terminal-and-keys`, `apps-and-ide` (optional) |
| [`modules/dictation-voxtype.md`](modules/dictation-voxtype.md) | `voxtype`, Parakeet model, user systemd service | Linux Wayland | `desktop-wayland` (for Niri triggers) |
| [`modules/os-arch.md`](modules/os-arch.md) | `yay`, `makepkg.conf`, `paccache`, optional system services | Arch Linux | None |

### 5. Execute, verify, and report

Execute agreed modules in dependency order. Every module is complete only when all of its **Verify** checks pass. Finish with a concise report covering:
- What was installed or adapted (and where)
- Any files skipped or declined
- Backup directory path, if any backups were created
- Manual post-setup steps (secrets, logins, keys: SSH/GPG/age keys, `gh auth login`, `pi` provider auth, `tailscale up`, `~/notes` and `~/org-agenda` sync)
