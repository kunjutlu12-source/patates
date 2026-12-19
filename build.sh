#!/bin/bash
# Builds Potato-amd64.iso in /build. Run as root on Ubuntu 24.04.
# Expects Prism Launcher's official Linux AppImage at dl/prism.AppImage
set -euxo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
export VERSION=$(cat "$HERE/VERSION")
REPO=${GITHUB_REPOSITORY:-kunjutlu12-source/patates}
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin grub-common mtools dosfstools librsvg2-bin fonts-dejavu-core
B=/build; R=$B/root
rm -rf $B/art $B/debs $B/pkg; mkdir -p $B/art $B/debs $B/pkg
cp "$HERE"/src/{pkgs.sh,brand.sh,chroot.sh,iso.sh} $B/
sed -i "s/@VERSION@/$VERSION/g" $B/brand.sh
chmod +x $B/*.sh
python3 "$HERE/src/art.py" $B/art
for f in $B/art/*.svg; do rsvg-convert "$f" -o "${f%.svg}.png"; done

deb() { # name, depends, description
  mkdir -p $B/pkg/$1/DEBIAN
  printf 'Package: %s\nVersion: %s\nArchitecture: amd64\nMaintainer: %s\nDepends: %s\nDescription: %s\n' "$1" "$VERSION" "$REPO" "$2" "$3" > $B/pkg/$1/DEBIAN/control
  dpkg-deb -Zxz --root-owner-group --build $B/pkg/$1 $B/debs/$1_${VERSION}_amd64.deb
}

# potato-system: wallpaper, logo, updater
P=$B/pkg/potato-system
install -D -m644 $B/art/wall.png $P/usr/share/potato/wallpaper.png
install -D -m644 $B/art/logo.png $P/usr/share/potato/logo.png
install -D -m644 $B/art/logo.png $P/usr/share/pixmaps/potato.png
echo "$VERSION" > $P/usr/share/potato/version
install -D -m755 "$HERE/src/system/first-login.sh" $P/usr/share/potato/first-login.sh
install -D -m755 "$HERE/src/system/update-check.sh" $P/usr/share/potato/update-check.sh
install -D -m755 "$HERE/src/system/potato-update" $P/usr/bin/potato-update
sed -i "s|@REPO@|$REPO|" $P/usr/bin/potato-update
T=$P/usr/share/plymouth/themes/potato
mkdir -p $T $P/etc/default/grub.d
cp "$HERE"/src/system/plymouth/potato.{plymouth,script} $T/
for n in logo track fill; do cp $B/art/splash-$n.png $T/$n.png; done
printf 'GRUB_DISTRIBUTOR="Potato"\nGRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=0 systemd.show_status=false vt.global_cursor_default=0"\n' > $P/etc/default/grub.d/99-potato.cfg
# Ubuntu's 50-ubuntu.conf starts the GNOME session; Potato only has XFCE, so GNOME crashed on login
mkdir -p $P/etc/lightdm/lightdm.conf.d
printf '[Seat:*]\nuser-session=xfce\nautologin-session=xfce\n' > $P/etc/lightdm/lightdm.conf.d/99-potato.conf
mkdir -p $P/etc/xdg/autostart $P/usr/share/applications $P/etc/apt/apt.conf.d $P/DEBIAN
desk() { printf '[Desktop Entry]\nType=Application\nName=%s\nExec=%s\nIcon=/usr/share/potato/logo.png\n%s\n' "$2" "$3" "$4" > "$1"; }
desk $P/etc/xdg/autostart/potato-first-login.desktop "Potato setup" /usr/share/potato/first-login.sh "NoDisplay=true"
desk $P/etc/xdg/autostart/potato-update-check.desktop "Potato update check" /usr/share/potato/update-check.sh "NoDisplay=true"
desk $P/usr/share/applications/potato-update.desktop "Potato Update" 'xfce4-terminal --title="Potato Update" --hold -e potato-update' "Categories=System;"
# updates are driven by Potato Update, not Ubuntu's background updater
printf 'APT::Periodic::Update-Package-Lists "0";\nAPT::Periodic::Unattended-Upgrade "0";\n' > $P/etc/apt/apt.conf.d/99-potato-updates
cat > $P/DEBIAN/postinst <<P
#!/bin/sh
f=/usr/lib/os-release
if grep -q '^ID=potato' \$f 2>/dev/null; then
  sed -i -e 's/^VERSION_ID=.*/VERSION_ID="$VERSION"/' -e 's/^VERSION=.*/VERSION="$VERSION"/' -e 's/^PRETTY_NAME=.*/PRETTY_NAME="Potato $VERSION"/' \$f
fi
t=/usr/share/plymouth/themes/potato/potato.plymouth
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \$t 200
update-alternatives --set default.plymouth \$t
# on an installed system (an update), apply the boot screen now
if [ -d /run/systemd/system ] && ! grep -q boot=casper /proc/cmdline; then
  update-initramfs -u || true
  if [ -f /boot/grub/grub.cfg ]; then update-grub || true; fi
fi
exit 0
P
chmod 755 $P/DEBIAN/postinst
deb potato-system "curl, zenity, libarchive-tools, plymouth, plymouth-themes" "Potato desktop branding and Potato Update"

# potatomc: official Prism Launcher build + our launcher entry and background
M=$B/pkg/potatomc
X=$(mktemp -d)
cp "$HERE/dl/prism.AppImage" $X/p; chmod +x $X/p
(cd $X && ./p --appimage-extract >/dev/null)
mkdir -p $M/opt; mv $X/squashfs-root $M/opt/potatomc; rm -rf $X
find $M/opt/potatomc -name '*updater*' -type f -delete
chmod -R a+rX $M/opt/potatomc
install -D -m755 "$HERE/src/potatomc/potatomc" $M/usr/bin/potatomc
install -D -m644 $B/art/wall.png $M/usr/share/potatomc/potato.png
install -D -m644 $B/art/logo.png $M/usr/share/pixmaps/potatomc.png
mkdir -p $M/usr/share/applications
printf '[Desktop Entry]\nType=Application\nName=PotatoMC\nComment=Minecraft launcher, based on Prism Launcher\nExec=potatomc\nIcon=potatomc\nCategories=Game;\n' > $M/usr/share/applications/potatomc.desktop
deb potatomc "libopengl0, libgl1, libxcb-cursor0" "PotatoMC, a Minecraft launcher based on Prism Launcher (GPL-3.0)"

rm -rf $R
debootstrap --arch=amd64 --variant=minbase noble $R http://archive.ubuntu.com/ubuntu/
cp $B/pkgs.sh $R/tmp/
$B/chroot.sh bash /tmp/pkgs.sh
mkdir $R/tmp/debs; cp $B/debs/*.deb $R/tmp/debs/
$B/chroot.sh bash -c 'export DEBIAN_FRONTEND=noninteractive LC_ALL=C; apt-get install -y /tmp/debs/*.deb'
cp $B/brand.sh $R/tmp/
$B/chroot.sh bash /tmp/brand.sh
# installer-only files
I=$R/usr/share/potato-installer
mkdir -p $I/img $I/modules
cp -r "$HERE/src/installer/potatoextras" $I/modules/
for f in $B/art/opt-*.png; do n=$(basename $f); cp $f $I/img/${n#opt-}; done
mv $R/usr/share/potato/install-potato.desktop $I/
cp $B/art/logo.png $R/etc/calamares/branding/potato/logo.png
install -D -m755 "$HERE/src/installer/extras-run" $R/usr/lib/potato-extras/run
install -D -m755 "$HERE/src/installer/find-medium" $R/usr/lib/potato-extras/find-medium
install -m644 "$HERE/src/installer/potato-extras.service" $R/etc/systemd/system/
mkdir -p $R/etc/systemd/system/multi-user.target.wants
ln -sf ../potato-extras.service $R/etc/systemd/system/multi-user.target.wants/
$B/iso.sh
