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
| Tree-sitter CLI | `tree-sitter-cli` | `tree-sitter-cli` | `cargo`/`npm` or distro pkg | `tree-sitter-cli` |
| Docs & help | `man-db man-pages tealdeer` | `tealdeer` | `man-db manpages tealdeer` | `man-db man-pages tealdeer` |
| Network & transfer | `aria2 wget unzip` | `aria2 wget unzip` | `aria2 wget unzip` | `aria2 wget unzip` |
| Terminal & debug | `rlwrap strace btop` | `rlwrap btop` | `rlwrap strace btop` | `rlwrap strace btop` |
| Password store | `pass` | `pass` | `pass` | `pass` |
| KDL formatting | `kdlfmt` | `cargo install kdlfmt` | `cargo install kdlfmt` | `cargo install kdlfmt` |
| Containers & VPN | `docker docker-compose tailscale` | OrbStack / Docker Desktop, `tailscale` | `docker.io docker-compose-plugin`, Tailscale repo | `docker-cli docker-compose`, Tailscale repo |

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
rust = { version = "stable", components = ["rust-analyzer", "rust-src"] }
cargo-binstall = "latest"
uv = "latest"
ruff = "latest"
ty = "latest"
prettier = "latest"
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

# Agents and Java code indexing
"npm:@earendil-works/pi-coding-agent" = "latest"
"github:slgobinath/java-index" = "latest"

# Kubernetes and secrets
kubectl = "latest"
k9s = "latest"
flux2 = "latest"
talosctl = "latest"
"aqua:getsops/sops" = "3.13.3"

[settings]
# Skip minimum-release-age supply-chain cooldown for trusted fast-moving repos
minimum_release_age_excludes = [
  "github:favetelinguis/hindsight",
  "npm:@earendil-works/pi-coding-agent",
]
```

### 4. Cargo extras (optional)

When Rust tooling is selected and the user wants mutation testing or release tooling:
- `cargo binstall cargo-mutants`
- `cargo binstall cargo-dist` (provides `dist`)

## Configure & adapt

- **User-local npm prefix**: if `npm` is used for any global package, configure `~/.npmrc` with `prefix=<resolved $HOME>/.local/npm` (never hardcode another user's path) so global installs never require root. Ensure `$HOME/.local/npm/bin` is on `PATH` (see [`shell.md`](shell.md)).
- **Existing `mise` config**: merge missing entries into `${XDG_CONFIG_HOME:-$HOME/.config}/mise/config.toml` instead of replacing host-specific pins.
- **SOPS age keys**: do not copy keys; remind the user to provision `${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt` manually if they decrypt SOPS files.

## Verify

- `mise --version` and `mise doctor` succeed.
- `mise ls` shows every requested tool installed without missing-runtime errors.
- `command -v <tool>` resolves for each tool selected in scope.
