# Potato 🥔

A Linux distribution based on Ubuntu 24.04 LTS, with XFCE.

**Download:** [Potato-amd64.iso](../../releases/latest/download/Potato-amd64.iso)

- Installer asks which browser you want (Firefox, Opera, Google Chrome)
- Optional PotatoMC, a Minecraft launcher based on [Prism Launcher](https://github.com/PrismLauncher/PrismLauncher) (GPL-3.0)
- Optional Wine, Lutris, VirtualBox
- Potato Update upgrades the system from this repo's releases

64-bit x86, UEFI and legacy BIOS. Turn Secure Boot off. 4 GB RAM and 25 GB disk recommended.

## Releasing an update
Change the number in `VERSION` (for example `1.1` to `1.2`) and push. GitHub builds, tests and publishes it, and installed systems will offer the update.
