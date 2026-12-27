# Packages and Mise

## Platform scope

Any OS (Linux, macOS, WSL, headless servers). `mise` is the primary cross-platform tool manager so CLI tools stay identical across operating systems. System package managers supply only OS-level utilities, compilers, daemons, and GUI apps.

## Dependencies

None.

## Install

### 1. Install `mise`

Ask before installing if missing:
- **Arch Linux**: `sudo pacman -S mise`
- **macOS (Homebrew)**: `brew install mise`
- **Debian / Ubuntu / Fedora / other**: follow the official installer (`curl https://mise.run | sh`) or distro package repository.

### 2. System CLI packages

Install only what the agreed scope needs. Ask before invoking the system package manager.

| Purpose | Arch (`pacman`) | macOS (`brew`) | Debian / Ubuntu (`apt`) | Fedora (`dnf`) |
|---|---|---|---|---|
| Core VCS & build | `git base-devel clang` | `git` (Xcode CLT) | `git build-essential clang` | `git @development-tools clang` |
| Docs & help | `man-db man-pages` | (built-in `man`) | `man-db manpages` | `man-db man-pages` |
| Network & transfer | `aria2 wget unzip` | `aria2 wget unzip` | `aria2 wget unzip` | `aria2 wget unzip` |
| Terminal & debug | `rlwrap strace` | `rlwrap` | `rlwrap strace` | `rlwrap strace` |
| Password store | `pass` | `pass` | `pass` | `pass` |
| Containers & VPN | `podman podman-compose podman-docker tailscale` | `podman podman-compose`, `tailscale` | `podman podman-compose`, Tailscale repo | `podman podman-compose podman-docker`, Tailscale repo |

### 3. `mise` tools

When setting up a single tool, add only its matching `[tools]` entry rather than installing the whole catalog. For full toolchain setup, merge the entries below into `${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml` and run `mise install`:

```toml
[tools]
# Languages and language servers
node = "latest"
pnpm = "latest"
bun = "latest"
java = "latest"
maven = "latest"
jbang = "latest"
quarkus = "latest"
go = "latest"
"go:golang.org/x/tools/gopls" = "latest"
rust = { version = "stable", components = ["rust-analyzer", "rust-src"] }
cargo-binstall = "latest"
cargo-dist = "latest"
uv = "latest"
ruff = "latest"
ty = "latest"
prettier = "latest"
"github:hougesen/kdlfmt" = "latest"
"npm:typescript-language-server" = "latest"

# Forges and code workflow
gh = "latest"
"forgejo:forgejo-contrib/forgejo-cli" = "latest"
"github:max-sixty/worktrunk" = "latest"
"github:Dicklesworthstone/beads_rust" = "latest"
"github:Dicklesworthstone/beads_viewer" = "latest"

# CLI navigation, search, and terminal multiplexer
"github:favetelinguis/hindsight" = "latest"
"github:ogulcancelik/herdr" = "latest"
"github:junegunn/fzf" = "latest"
"github:BurntSushi/ripgrep" = "latest"
"github:sharkdp/fd" = "latest"
"github:ajeetdsouza/zoxide" = "latest"
tokei = "latest"
btop = "latest"

# Agents and Java code indexing
"npm:@earendil-works/pi-coding-agent" = "latest"
"npm:openclaw" = "latest"
"github:slgobinath/java-index" = "latest"

# Kubernetes, infrastructure, and secrets
kubectl = "latest"
k9s = "latest"
flux2 = "latest"
talosctl = "latest"
"aqua:getsops/sops" = "3.13.3"
"github:coreos/butane" = "latest"

[settings]
# Skip minimum-release-age supply-chain cooldown for trusted fast-moving repos
minimum_release_age_excludes = [
  "github:favetelinguis/hindsight",
  "npm:@earendil-works/pi-coding-agent",
]
```

## Configure & adapt

- **Existing `mise` config**: merge missing entries into `${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml` instead of replacing host-specific pins.
- **SOPS age keys**: do not copy keys; remind the user to provision `${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt` manually if they decrypt SOPS files.

## Verify

- `mise --version` and `mise doctor` succeed.
- `mise ls` shows every requested tool installed without missing-runtime errors.
- `command -v <tool>` resolves for each tool selected in scope.
