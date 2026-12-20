# Git and Worktrees

## Platform scope

Any OS (Linux, macOS, WSL, headless servers).

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for `git`, `gh`, `worktrunk` (`wt`), and `pi` (optional, for commit message generation).

## Install

- `git` (and optional `git-lfs`) via OS package manager.
- `gh` and `github:max-sixty/worktrunk` via `mise` (see [`packages-and-mise.md`](packages-and-mise.md)).

## Configure & adapt

### 1. Git global settings

Use `git config --global` to merge settings without overwriting host-specific includes, signing keys, or credential helpers:
- Default branch: `git config --global init.defaultBranch main`
- Aliases:
  - `git config --global alias.st '!git status --short --branch; git diff HEAD --stat'`
  - `git config --global alias.lg 'log --graph --decorate --oneline --all'`
- Git LFS (only if `git-lfs` is installed): run `git lfs install`.
- **Identity**: inspect `git config --global user.name` and `git config --global user.email`. If either is empty, **ask the user** for the name and email to use on this machine and set them; never hardcode personal details.

### 2. Global gitignore

Merge into `${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore` (create the directory if needed; Git reads this path automatically unless `core.excludesFile` overrides it):

```gitignore
**/.claude/settings.local.json
```

### 3. Worktrunk (`wt`)

Configure `${XDG_CONFIG_HOME:-$HOME/.config}/worktrunk/config.toml` so worktrees share Herdr's layout (`~/.herdr/worktrees/<repo>/<branch>`) and use headless `pi` for commit messages when `pi` is installed:

```toml
# Match Herdr's worktree layout: ~/.herdr/worktrees/<repo>/<branch>
worktree-path = "~/.herdr/worktrees/{{ repo }}/{{ branch | sanitize }}"
skip-commit-generation-prompt = true

[commit.generation]
command = "pi --no-session --no-tools --no-mcp --no-extensions --no-skills --no-prompt-templates --no-context-files --thinking off -p"
```

If `pi` is not installed on the target machine, omit the `[commit.generation]` section and note it in the report.

Ensure shell integration for `wt` is enabled in [`shell.md`](shell.md).

### 4. GitHub CLI (`gh`)

No extra extensions are required. Remind the user to run `gh auth login` after setup if not already authenticated.

## Verify

- `git config --global --list` shows `init.defaultbranch=main`, `alias.st`, `alias.lg`, and valid `user.name` / `user.email`.
- `${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore` contains `**/.claude/settings.local.json`.
- `gh --version` and `wt --version` succeed.
- `wt config show` parses `${XDG_CONFIG_HOME:-$HOME/.config}/worktrunk/config.toml` without errors.
