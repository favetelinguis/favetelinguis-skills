# Emacs

## Platform scope

Any OS (Linux, macOS, WSL, headless servers). Configured for terminal (TTY) Emacs 31 via `emacs --daemon` and `emacsclient -t`, using Elpaca and Modus Operandi Tinted.

## Dependencies

- [`shell.md`](shell.md) (optional) for `ALTERNATE_EDITOR=""`, `EDITOR`/`VISUAL`/`GIT_EDITOR`, `xterm-direct` 24-bit TTY color, and `e`/`ec`/`ecn` aliases.
- Optional runtime tools referenced by `init.el`: `git`, `ripgrep`, `zoxide` (for `consult-zoxide` on `C-c j` and `j` in Dired), `pass`, `go` and `gopls` (for `go-ts-mode` / `go-mod-ts-mode` / `go-work-ts-mode` with Eglot and `gofmt` via Apheleia), and `~/org-agenda` / `~/notes` directories.

## Install

Check for Emacs 31+ and Git. Ask before installing software or starting a network operation:
- **Arch Linux**: `sudo pacman -S emacs-wayland git` (or `emacs-nox` on headless hosts).
- **macOS**: Homebrew Emacs 31 build (for example `brew install --cask emacs` or `emacs-plus@31` with native-comp) and `git`.
- **Debian / Ubuntu / Fedora**: distro Emacs 31 package if available, or build Emacs 31 from source with tree-sitter and native-comp.

Report if installed Emacs is older than 31 and confirm with the user before proceeding.

## Configure & adapt

Install copies of [`../templates/emacs/early-init.el`](../templates/emacs/early-init.el) and [`../templates/emacs/init.el`](../templates/emacs/init.el) to `~/.emacs.d/early-init.el` and `~/.emacs.d/init.el`. Leave `custom.el`, runtime data, Elpaca packages, credentials, and any host-local files untouched.

1. **Inspect destination and detect conflicts**:
   - Compare each template with its counterpart under `~/.emacs.d/`.
   - Treat symlinks, non-regular files, and a symlinked `~/.emacs.d` directory as conflicts, not targets to follow.
   - Check for competing init files (`~/.emacs.el`, `~/.emacs`, `~/.emacs.elc`, `~/.emacs.d/early-init.elc`, `~/.emacs.d/init.elc`) that can shadow the installed files.
2. **Confirm before replacing**:
   - Show the user which files are new, identical, or conflicting.
   - If `~/.emacs.d` is a symlink or non-directory, a target is a symlink or non-regular file, or a competing init file exists, stop and ask the user how to resolve it.
   - Ask before replacing any differing regular file.
3. **Back up and install atomically**:
   - Create `~/.emacs.d` if needed.
   - Leave identical files untouched.
   - Before replacing approved differing files, copy them with metadata (`cp -p`) into a new uniquely named backup directory under `$HOME`.
   - Write each new or approved file to a temporary file in `~/.emacs.d/` and rename it into place so existing hard links are not modified.
   - If the user declines a file, leave it untouched and report a partial install.
4. **First startup and platform notes**:
   - Tell the user that first startup runs Elpaca bootstrap and requires network access: launch `emacs -nw` once to complete package builds, then use `emacsclient -t` (or `e`).
   - On macOS, if Emacs is started as a `launchd` daemon instead of from a login shell, note that it may not inherit `PATH` unless `exec-path-from-shell` is added or the daemon is spawned from the shell via `ALTERNATE_EDITOR=""`.
   - Offer to configure shell wiring from [`shell.md`](shell.md) if not already set up.

## Verify

- `emacs --version` reports Emacs 31+ (or the user-approved version).
- `cmp` / `diff -u` confirms every installed file matches its template in `templates/emacs/` (for all approved files).
- No competing `~/.emacs`, `~/.emacs.el`, or stale `.elc` files shadow `~/.emacs.d/{early-init,init}.el`.
