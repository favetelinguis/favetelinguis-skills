# Arch Linux Packaging and System Services

## Platform scope

Arch Linux (and Arch-based distributions) only. Skip on all other operating systems. Hardware-specific rules (such as laptop battery thresholds or GPU/CPU microcode) are intentionally excluded so this module stays host-agnostic across Arch machines.

## Dependencies

None.

## Install

### 1. AUR helper (`yay`)

If `yay` is not installed, ask before building `yay-bin` from the AUR (requires `git` and `base-devel`):

```sh
git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
cd /tmp/yay-bin && makepkg -si
```

### 2. Maintenance packages

Ask before installing: `pacman-contrib` (provides `paccache.timer`), plus whichever optional system or container packages below the user wants on this host (`networkmanager`, `bluez`, `bluez-utils`, `podman`, `podman-compose`, `podman-docker`, `tailscale`, `keyd`, `nftables`, `snapper`, `zram-generator`).

## Configure & adapt

### 1. User `makepkg` override

Skip building `-debug` packages during AUR builds by writing `${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf`:

```sh
# Override system /etc/makepkg.conf: skip building -debug packages for AUR builds.
OPTIONS+=(!debug)
```

### 2. `yay` settings

Write `${XDG_CONFIG_HOME:-$HOME/.config}/yay/config.json`:

```json
{
  "cleanAfter": true,
  "removemake": "yes"
}
```

### 3. System services (opt-in per host)

Review each unit with the user and enable only those appropriate for the target machine (never enable root services without explicit approval):
- `paccache.timer` (automatic package cache cleanup)
- `NetworkManager.service` (networking)
- `bluetooth.service` (Bluetooth)
- `tailscaled.service` (Tailscale VPN; remind user to run `sudo tailscale up` afterward)
- `keyd.service` (keyboard modifier remapping; requires `/etc/keyd/default.conf` from [`terminal-and-keys.md`](terminal-and-keys.md))
- `nftables.service` (firewall, only when `/etc/nftables.conf` is configured)
- `snapper-timeline.timer` and `snapper-cleanup.timer` (only on Btrfs hosts with `snapper` configs already created)
- `zram-generator` (only when `/etc/systemd/zram-generator.conf` is configured)

### 4. Rootless Podman (optional, user-level)

If `podman` is installed, run containers rootless rather than enabling a system daemon:

- Confirm `/etc/subuid` and `/etc/subgid` contain a range for `$USER` (e.g. `<user>:100000:65536`).
- Configure default image search registries in `${XDG_CONFIG_HOME:-$HOME/.config}/containers/registries.conf`:

```toml
unqualified-search-registries = ["docker.io"]
```

- Enable the user-level Docker-compatible socket (for Testcontainers, Quarkus Dev Services, and `podman-docker` clients):

```sh
systemctl --user enable --now podman.socket
```

- Set `DOCKER_HOST=unix://${XDG_RUNTIME_DIR}/podman/podman.sock` in `${XDG_CONFIG_HOME:-$HOME/.config}/environment.d/95-podman.conf` (Wayland/systemd session) and export `DOCKER_HOST="unix://${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"` in your shell rc.
- Optional: create `/etc/containers/nodocker` (as root) to silence the `podman-docker` CLI emulation notice.

## Verify

- `yay --version` succeeds and `jq empty "${XDG_CONFIG_HOME:-$HOME/.config}/yay/config.json"` exits `0`.
- `${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf` contains `OPTIONS+=(!debug)`.
- `systemctl is-enabled <unit>` reports `enabled` for every system unit the user approved.
- If Podman is installed: `podman info --format '{{.Host.Security.Rootless}}'` prints `true`, `systemctl --user is-active podman.socket` prints `active`, and `podman run --rm hello-world` succeeds.
