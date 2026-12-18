#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive LC_ALL=C
cat > /etc/apt/sources.list <<S
deb http://archive.ubuntu.com/ubuntu noble main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-updates main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu noble-backports main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu noble-security main restricted universe multiverse
S
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d
apt-get update
apt-get -y dist-upgrade
apt-get install -y linux-generic linux-firmware initramfs-tools casper \
  systemd-sysv dbus-user-session sudo locales tzdata keyboard-configuration console-setup \
  network-manager network-manager-gnome wpasupplicant wireless-regdb \
  grub2-common grub-pc-bin grub-efi-amd64-bin efibootmgr os-prober \
  parted gdisk dosfstools e2fsprogs btrfs-progs ntfs-3g exfatprogs rsync squashfs-tools \
  xorg xserver-xorg-video-all xserver-xorg-input-all \
  xfce4 xfce4-goodies xfce4-terminal xfce4-whiskermenu-plugin lightdm lightdm-gtk-greeter lightdm-gtk-greeter-settings \
  pipewire-audio pavucontrol xfce4-pulseaudio-plugin blueman \
  calamares gparted \
  epiphany-browser mousepad ristretto atril xarchiver gnome-disk-utility gvfs-backends gvfs-fuse \
  arc-theme papirus-icon-theme fonts-dejavu fonts-noto-core fonts-noto-color-emoji \
  software-properties-gtk synaptic policykit-1-gnome \
  plymouth plymouth-themes zenity libnotify-bin libarchive-tools nano vim-tiny curl gnupg wget git htop neofetch less man-db bash-completion ca-certificates
