# Browser and IDEs

## Platform scope

GUI workstations on Linux and macOS.

## Dependencies

None.

## Install

Ask before installing any application:

### 1. Zen Browser (preferred web browser)

- **Arch Linux (AUR)**: `yay -S zen-browser-bin`
- **macOS (Homebrew)**: `brew install --cask zen`
- **Other Linux**: Flatpak (`flatpak install flathub app.zen_browser.zen`) or the official release tarball/AppImage from Zen Browser.

### 2. JetBrains Toolbox

- **Arch Linux (AUR)**: `yay -S jetbrains-toolbox`
- **macOS (Homebrew)**: `brew install --cask jetbrains-toolbox`
- **Other Linux**: official JetBrains Toolbox archive.

## Configure & adapt

### 1. Zen Browser as default browser

- On Linux Wayland/XDG, wire `http`, `https`, and `text/html` handlers to `zen.desktop` in `${XDG_CONFIG_HOME:-$HOME/.config}/mimeapps.list` (see [`desktop-wayland.md`](desktop-wayland.md)) or via `xdg-settings set default-web-browser zen.desktop`.
- On macOS, set Zen as the default browser in System Settings or from Zen's first-run prompt.

### 2. IdeaVim (`~/.ideavimrc`)

Install [`../templates/ideavimrc`](../templates/ideavimrc) as `~/.ideavimrc` (inspect first, back up on conflict, and replace only with approval). It configures:
- Space leader, system clipboard (`unnamed`), `NERDTree`, `commentary`, `surround`, `easymotion` (`;`)
- Harpooner slots (`M-j`/`M-k`/`M-l`/`M-;`) and quick menu (`<leader>hm`/`ha`)
- Project, navigation, refactor, and run/debug bindings
- Clojure / Cursive paredit, REPL, eval, and test bindings

Remind the user to install the **IdeaVim** (and **Harpooner** / **Cursive** if used) plugins inside JetBrains IDEs.

Ensure JetBrains Toolbox shell scripts are on `PATH` (see [`shell.md`](shell.md)) so Emacs's `C-c i` (`my/open-in-intellij`) can launch the IDE at the current file and line.

## Verify

- Zen Browser launches (`command -v zen-browser` on Linux, or `/Applications/Zen.app` on macOS).
- `~/.ideavimrc` matches [`../templates/ideavimrc`](../templates/ideavimrc).
