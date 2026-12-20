# Shell Environment

## Platform scope

Any OS. Primary target is Bash, with shell-agnostic specifications and idiomatic equivalents for Zsh, Fish, and minimal POSIX `sh`.

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) for optional shell-integrated tools (`mise`, `zoxide`, `fzf`, `hindsight`, `worktrunk`). Every hook below must guard with `command -v` so missing tools fail silently.

## Install

Use the host's installed shell (`$SHELL`). Ask before changing a user's login shell.

## Configure & adapt

Inspect existing rc/profile files first and merge missing sections without duplicating or removing host-specific settings (such as corporate proxy variables or machine aliases).

### 1. Deduplicated `PATH` setup (login profile)

Add these entries in order when their directories exist or will be used, deduplicating against existing `PATH`:
1. Prepend `$HOME/.local/share/mise/shims` (or `${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims`)
2. Prepend `$HOME/.local/npm/bin`
3. Prepend `$HOME/.local/bin`
4. Append `$HOME/.local/share/JetBrains/Toolbox/scripts` (on macOS: `$HOME/Library/Application Support/JetBrains/Toolbox/scripts`)

On Bash, place login `PATH` setup in `~/.bash_profile` and source `~/.bashrc` if it exists. On Zsh, place login `PATH` in `~/.zprofile`. On Fish, use `fish_add_path`.

### 2. Shell-agnostic prompt specification

Reproduce this exact 2-line prompt layout on whichever shell the host uses:
- **Line 1**: `[<exit_code>]` always appears **before** the path:
  - When exit code is `0`: `[0]` in default terminal foreground color.
  - When exit code is non-zero: `[<exit_code>]` in ANSI red (`31`).
  - Followed by a single space, then the full working directory with `$HOME` abbreviated as `~` in ANSI blue (`34`), reset to default color.
- **Line 2**: current background job count (`0`, `1`, ...) followed by `> `.
- **Ordering invariant**: capture the previous command's exit code **before** any other prompt hook (`zoxide`, `hindsight`, etc.) runs, and pass that exit code through unchanged.

Idiomatic implementations:

- **Bash (`~/.bashrc`)**: define `__build_prompt` and prepend it to `PROMPT_COMMAND` *after* all tool hooks are evaluated:
  ```bash
  __build_prompt() {
      local last_exit=$?
      local exit_seg
      if [ "$last_exit" -ne 0 ]; then
          exit_seg="\[\e[31m\][${last_exit}]\[\e[0m\]"
      else
          exit_seg="[${last_exit}]"
      fi
      PS1="${exit_seg} \[\e[34m\]\w\[\e[0m\]\n\j> "
      return "$last_exit"
  }

  # Prepend after tool init hooks so __build_prompt sees the real $?
  if [[ "$(declare -p PROMPT_COMMAND 2>/dev/null)" == "declare -a"* ]]; then
      PROMPT_COMMAND=(__build_prompt "${PROMPT_COMMAND[@]}")
  else
      PROMPT_COMMAND="__build_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
  fi
  ```

- **Zsh (`~/.zshrc`)**: native prompt expansion handles exit status and job count without extra hooks:
  ```zsh
  PROMPT=$'%(?.[%?].%F{red}[%?]%f) %F{blue}%~%f\n%j> '
  ```

- **Fish (`~/.config/fish/functions/fish_prompt.fish`)**:
  ```fish
  function fish_prompt
      set -l last_exit $status
      if test $last_exit -ne 0
          set_color red
          printf '[%d]' $last_exit
          set_color normal
      else
          printf '[0]'
      end
      printf ' '
      set_color blue
      printf '%s' (string replace -r "^$HOME" '~' $PWD)
      set_color normal
      printf '\n%d> ' (count (jobs))
  end
  ```

- **Minimal POSIX `sh` fallback**: where job count and pre-prompt exit hooks are unavailable, use `[0]` omission fallback with blue `$PWD`, newline, and `$ `.

### 3. Light-theme `LS_COLORS` (Modus Operandi Tinted)

Uses the terminal's 16-color ANSI palette so directory listings stay legible on light backgrounds (works on GNU `ls` / `dircolors`; on macOS BSD `ls`, set `CLICOLOR=1` and equivalent `LSCOLORS` or install GNU coreutils):

```sh
export LS_COLORS="rs=0:fi=0:di=1;34:ln=1;36:or=1;7;31:mi=1;7;31:ex=1;32:pi=33:so=1;35:bd=1;33:cd=1;33:su=7;31:sg=7;33:tw=7;32:ow=4;1;34:st=7;34:*.md=92:*.org=92:*.txt=92:*.rst=92:*.adoc=92:*.pdf=92:*.epub=92:*.toml=33:*.yaml=33:*.yml=33:*.json=33:*.jsonc=33:*.ini=33:*.conf=33:*.cfg=33:*.xml=33:*.env=33:*.csv=33:*.tar=31:*.tgz=31:*.gz=31:*.bz2=31:*.xz=31:*.zst=31:*.zip=31:*.7z=31:*.rar=31:*.deb=31:*.rpm=31:*.jar=31:*.war=31:*.png=35:*.jpg=35:*.jpeg=35:*.gif=35:*.webp=35:*.svg=35:*.ico=35:*.bmp=35:*.mp3=35:*.flac=35:*.ogg=35:*.wav=35:*.mp4=35:*.mkv=35:*.webm=35:*.mov=35:*.lock=90:*.log=90:*.bak=90:*.tmp=90:*.swp=90:*~=90:*.o=90:*.a=90:*.so=90:*.pyc=90:*.class=90:*.map=90"
```

### 4. Editor wiring (Emacs daemon + 24-bit TTY color)

An empty `ALTERNATE_EDITOR` makes `emacsclient` auto-start `emacs --daemon` when none is running. Passing `TERM=xterm-direct` (when that terminfo entry exists) gives the daemon 24-bit color because it ignores the client's `COLORTERM`:

```sh
export ALTERNATE_EDITOR=""
if infocmp xterm-direct >/dev/null 2>&1; then
    export EDITOR='env TERM=xterm-direct emacsclient -t'
else
    export EDITOR='emacsclient -t'
fi
export VISUAL="$EDITOR"
export GIT_EDITOR="$EDITOR"

alias e='TERM=$(infocmp xterm-direct >/dev/null 2>&1 && echo xterm-direct || echo "$TERM") emacsclient -t'
alias ec='emacsclient -c'
alias ecn='emacsclient -cn'
```

### 5. Tool activation order (strict)

Activate tools in this exact order (using the host shell's name in place of `bash` for `zsh` or `fish`):
1. **`mise`**: must run first so mise-managed binaries are on `PATH` for the hooks below (`eval "$(mise activate bash)"`).
2. **`zoxide`**: bound to `j` (`eval "$(zoxide init --cmd j bash)"`).
3. **`fzf`**: interactive TTY guard `[ -t 0 ] && [ -t 1 ]` before `eval "$(fzf --bash)"` (or `fzf --zsh`).
4. **`hindsight`**: **must run after `fzf`** so its `Ctrl-R` widget overrides fzf's history binding (`eval "$(hindsight init bash)"`).
5. **`worktrunk`**: `eval "$(command wt config shell init bash)"`.

### 6. History, aliases, secrets hook, and Linux Wayland auto-start

- **Bash history**: `HISTSIZE=10000`, `HISTFILESIZE=20000`, `HISTCONTROL=ignoreboth`, `shopt -s histappend`, `shopt -s checkwinsize`.
- **Listing aliases**: `alias ls='ls --color=auto'` and `alias ll='ls -lha --color=auto'` (adapt `-G` on macOS BSD `ls`).
- **Out-of-repo secrets hook**: `[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/shell/secrets.sh" ] && . "${XDG_CONFIG_HOME:-$HOME/.config}/shell/secrets.sh"`. Never create or populate `secrets.sh` with credentials.
- **Optional static lib paths**: only add `LIBRARY_PATH="$HOME/lib..."` and `CPATH="$HOME/include"` if the user builds local C libraries under `$HOME`.
- **Linux TTY1 auto-start for Niri** (only when [`desktop-wayland.md`](desktop-wayland.md) is installed and no display manager is used): in `~/.bash_profile` (or `~/.zprofile`):
  ```sh
  if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = "1" ]; then
      exec niri-session -l
  fi
  ```

## Verify

- Syntax check passes (`bash -n ~/.bashrc ~/.bash_profile`, `zsh -n ~/.zshrc`, or `fish -n`).
- Testing the prompt function prints `[0] <blue path>` on exit `0` and `<red [N]> <blue path>` on non-zero exit while preserving `$?`.
- Opening a fresh login shell resolves `mise`, `j` (zoxide), `hindsight` on `Ctrl-R`, and `wt` (for whichever tools are installed).
