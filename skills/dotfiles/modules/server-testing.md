# Server Testing Stack (QEMU/KVM + libvirt + Butane)

## Platform scope

Linux hosts with hardware virtualization (KVM / `/dev/kvm`). Covers a local VM lab for testing server images (such as Fedora CoreOS / Ignition-configured guests) using `virt-install` and `virsh` for CLI workflows, `virt-manager` when a graphical console is needed, and `butane` for authoring Ignition configs. On macOS or hosts without KVM, adapt with a host hypervisor (for example QEMU/HVF or Lima/OrbStack) rather than enabling `libvirtd`.

## Dependencies

- [`packages-and-mise.md`](packages-and-mise.md) (for `butane`, managed via `mise`).

## Install

Ask before installing OS packages or `mise` tools.

### 1. OS virtualization stack

Match QEMU to the architectures you need:
- **`qemu-desktop`** (default for `x86_64` workstations): includes `qemu-base` (`qemu-system-x86`, `qemu-img`, `virtiofsd`) plus desktop display, audio, SPICE, and USB support for `virt-manager`. Fewer packages than `qemu-full`.
- **`qemu-full`**: use only if you need multi-architecture emulation (for example `aarch64` or `riscv64` guests on `x86_64`).
- **`qemu-base`**: use on headless hosts where `virt-manager` is not needed.

**Arch Linux (`extra`):**

```sh
sudo pacman -S qemu-desktop libvirt virt-install virt-manager dnsmasq edk2-ovmf
```

Ensure `iptables-nft` and `nftables` are installed for libvirt's `default` NAT network (on Arch, `dnsmasq` already depends on `nftables`).

**Other Linux distributions:**

Install the equivalent packages from the distro package manager (`qemu-kvm` / `qemu-system-x86`, `libvirt`, `virtinst` / `virt-install`, `virt-manager`, `dnsmasq`, and `ovmf` / `edk2-ovmf`).

### 2. `butane` via `mise`

Install `butane` as a portable CLI devtool through `mise` (also listed in [`packages-and-mise.md`](packages-and-mise.md)):

```sh
mise use -g github:coreos/butane@latest
```

## Configure & adapt

Ask before enabling root services, modifying group membership, or starting virtual networks.

### 1. Enable and start `libvirtd`

```sh
sudo systemctl enable --now libvirtd.service
```

### 2. Grant user access to libvirt

```sh
sudo usermod -aG libvirt "$USER"
```

Log out and back in (or run `newgrp libvirt` in the current shell) so the new group membership takes effect. Until then, `virsh` commands against the system URI require `sudo`.

### 3. Autostart and start the `default` NAT network

```sh
sudo virsh net-autostart default
sudo virsh net-start default
```

If `net-start default` fails with a firewall error, check `firewall_backend` in `/etc/libvirt/network.conf` (modern libvirt supports `nftables` and `iptables`) and verify that `nftables.service` or `iptables-nft` is not conflicting with libvirt's rules.

### 4. Terminal-first usage notes

Prefer `virsh`, `virt-install`, and `butane` from the terminal for repeatable server test runs. Use `virt-manager` only when you want a graphical VM console or interactive viewer. For UEFI guests, select the OVMF firmware provided by `edk2-ovmf` (for example `--boot uefi` with `virt-install`).

## Verify

- `ls -l /dev/kvm` exists and is accessible.
- `systemctl is-enabled libvirtd.service` prints `enabled` and `systemctl is-active libvirtd.service` prints `active`.
- `id -nG` includes `libvirt` (after logging out/in or running `newgrp libvirt`).
- `virsh -c qemu:///system net-list --all` shows `default` as `active` and `autostart: yes`.
- `virt-install --version`, `qemu-system-x86_64 --version`, and `butane --version` succeed.
- Optional host check: `virt-host-validate qemu` reports passing checks for virtualization, KVM, and networking.
