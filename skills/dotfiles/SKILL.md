---
name: dotfiles
description: Install personal dotfiles on this machine.
disable-model-invocation: true
---

# Dotfiles

## Install Emacs

Install copies of [`resources/emacs/`](resources/emacs/) as `~/.emacs.d/early-init.el` and `~/.emacs.d/init.el`, the default Emacs configuration. Leave `custom.el`, runtime data, packages, credentials, and `local_only/` on the machine untouched.

1. Check for Emacs 31 and Git. Report missing prerequisites and explain that Elpaca needs network access on first startup; ask before installing software or starting a network operation. Inspect the destination and compare each resource with its counterpart. Treat symlinks, non-regular files, and a symlinked destination directory as conflicts, not as files to follow. Check for `~/.emacs.el`, `~/.emacs`, `~/.emacs.elc`, and `~/.emacs.d/{early-init,init}.elc`, which can take precedence over the installed files.
2. Show the user which files are new, identical, or conflicting. Ask before replacing any conflicting file. If an existing destination is a symlink or not a directory, an existing target is a symlink or not a regular file, or a competing init file exists, stop and ask the user to resolve it.
3. Create the destination if needed. Leave identical files alone. Before replacing approved, differing regular files, copy them with their metadata into a new uniquely named backup directory under the home directory. Install new and approved files as copies, using temporary files and renaming them into place so existing hard links are not modified. Leave all other files untouched. If the user declines a replacement, leave that file untouched and report the partial install.
4. Compare every installed file with its resource and report the results and backup path, if any. Tell the user to start Emacs with `emacs -nw` (for initial Elpaca bootstrap) or `emacsclient -t`; startup may bootstrap Elpaca and download packages. The config uses `~/org-agenda`, `~/notes`, optional external tools, and the pi agent's local OpenRouter credentials for gptel; those are not installed by this skill.
5. Recommend configuring the user's shell so `emacsclient -t` is always used and automatically starts `emacs --daemon` when no server is running (via an empty `ALTERNATE_EDITOR`). Always ask the user first whether they want this added to their shell config, and confirm which shell they use (`zsh`, `bash`, or `nushell`). Do not modify any shell file unless the user approves. If approved, inspect the target file first to avoid duplicating existing entries, then add:
   - `zsh` (`~/.zshrc`) or `bash` (`~/.bashrc`):
     ```sh
     export ALTERNATE_EDITOR=""
     export EDITOR="emacsclient -t"
     export VISUAL="emacsclient -t"
     alias e="emacsclient -t"
     ```
   - `nushell` (`config.nu` / `$nu.config-path`):
     ```nu
     $env.ALTERNATE_EDITOR = ""
     $env.EDITOR = "emacsclient -t"
     $env.VISUAL = "emacsclient -t"
     alias e = emacsclient -t
     ```
