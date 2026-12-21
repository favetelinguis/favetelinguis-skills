---
name: local-os-testing
description: Local VM stack for testing or running OSes on this machine (QEMU/KVM, libvirt, virt-install, virsh, virt-manager, edk2-ovmf, butane). Use when spinning up, provisioning, or troubleshooting a local guest OS or server VM.
---

# Local OS Testing Stack

Use this machine's native KVM/libvirt stack when testing or running guest OSes locally:

- **Hypervisor & daemon**: QEMU/KVM (`qemu-desktop`, `x86_64` guests, `/dev/kvm`) managed by `libvirtd.service` at `qemu:///system` (user is in the `libvirt` group).
- **CLI workflow (preferred)**: `virt-install` to create VMs and `virsh -c qemu:///system` to inspect, control, snapshot, and tear down guests.
- **Networking**: libvirt `default` NAT network backed by `dnsmasq` (autostarted, persistent).
- **UEFI firmware**: `edk2-ovmf` (`/usr/share/edk2/x64/`); pass `--boot uefi` to `virt-install` for UEFI guests.
- **Ignition provisioning**: `butane` (managed via `mise`) to transpile YAML configs into Ignition JSON for Fedora CoreOS or Ignition-based guests.
- **Graphical console**: `virt-manager` when an interactive display is needed; prefer serial console (`--graphics none --console pty,target_type=serial`) for headless server tests.

## Notes

- Target `qemu:///system` and `--network network=default` by default.
- If `virsh -c qemu:///system` reports permission denied in an older shell, run `newgrp libvirt` or log out and back in.
- Keep guest images and scratch disks in a clear local directory and clean up test VMs with `virsh -c qemu:///system destroy <name>` and `virsh -c qemu:///system undefine --nvram --remove-all-storage <name>`.
