#!/bin/bash
# Builds Patates-1.0-amd64.iso in /build. Run as root on Ubuntu 24.04.
set -euxo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin grub-common mtools dosfstools librsvg2-bin fonts-dejavu-core
mkdir -p /build
cp "$HERE"/src/* /build/
chmod +x /build/*.sh
R=/build/root
debootstrap --arch=amd64 --variant=minbase noble $R http://archive.ubuntu.com/ubuntu/
cp /build/pkgs.sh $R/tmp/
/build/chroot.sh bash /tmp/pkgs.sh
cp /build/brand.sh $R/tmp/
/build/chroot.sh bash /tmp/brand.sh
rsvg-convert /build/logo.svg -o $R/usr/share/patates/logo.png
rsvg-convert /build/wall.svg -o $R/usr/share/patates/wallpaper.png
cp $R/usr/share/patates/logo.png $R/etc/calamares/branding/patates/
cp $R/usr/share/patates/logo.png $R/usr/share/pixmaps/patates.png
/build/iso.sh
