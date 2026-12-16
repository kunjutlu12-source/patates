#!/bin/bash
set -e
export LC_ALL=C
S=/usr/share/patates; mkdir -p $S

# identity
dpkg-divert --add --rename --divert /usr/lib/os-release.ubuntu /usr/lib/os-release
cat > /usr/lib/os-release <<X
PRETTY_NAME="Patates 1.0 (Kumpir)"
NAME="Patates"
VERSION_ID="1.0"
VERSION="1.0 (Kumpir)"
VERSION_CODENAME=noble
ID=patates
ID_LIKE="ubuntu debian"
UBUNTU_CODENAME=noble
LOGO=patates
X
cat > /etc/lsb-release <<X
DISTRIB_ID=Patates
DISTRIB_RELEASE=1.0
DISTRIB_CODENAME=noble
DISTRIB_DESCRIPTION="Patates 1.0 (Kumpir)"
X
printf 'Patates 1.0 \\n \\l\n\n' > /etc/issue
echo patates > /etc/hostname
printf '127.0.0.1 localhost\n127.0.1.1 patates\n::1 localhost ip6-localhost ip6-loopback\n' > /etc/hosts
rm -f /etc/update-motd.d/10-help-text /etc/update-motd.d/50-motd-news
echo 'GRUB_DISTRIBUTOR="Patates"' > /etc/default/grub.d/99-patates.cfg
cat > /etc/casper.conf <<X
export USERNAME="patates"
export USERFULLNAME="Patates Live"
export HOST="patates"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="Patates"
X

# network: let NetworkManager handle everything
mkdir -p /etc/netplan
printf 'network:\n  version: 2\n  renderer: NetworkManager\n' > /etc/netplan/01-network-manager-all.yaml
chmod 600 /etc/netplan/01-network-manager-all.yaml
touch /etc/NetworkManager/conf.d/10-globally-managed-devices.conf

# neofetch
mkdir -p /etc/neofetch
cat > $S/ascii.txt <<'X'
      .-''''''-.
    .'          '.
   /   .          \
  |                |
  |         .      |
  |                |
   \    .    .    /
    '.          .'
      '-......-'
     P A T A T E S
X
printf "alias neofetch='neofetch --ascii /usr/share/patates/ascii.txt --ascii_colors 3'\n" >> /etc/skel/.bashrc

# desktop defaults
X=/etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml; mkdir -p $X
cat > $X/xsettings.xml <<X
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Arc-Dark"/>
    <property name="IconThemeName" type="string" value="Papirus-Dark"/>
  </property>
</channel>
X
cat > $S/first-login.sh <<'X'
#!/bin/sh
W=/usr/share/patates/wallpaper.png
if [ ! -e "$HOME/.config/.patates-wallpaper" ]; then
  sleep 4
  for m in $(xrandr | awk '/ connected/{print $1}'); do
    for w in 0 1 2 3; do
      p=/backdrop/screen0/monitor$m/workspace$w
      xfconf-query -c xfce4-desktop -p $p/last-image -n -t string -s $W
      xfconf-query -c xfce4-desktop -p $p/image-style -n -t int -s 5
    done
  done
  xfdesktop --reload
  touch "$HOME/.config/.patates-wallpaper"
fi
if grep -q boot=casper /proc/cmdline; then
  D=$(xdg-user-dir DESKTOP); mkdir -p "$D"
  F="$D/install-patates.desktop"
  cp /usr/share/patates/install-patates.desktop "$F"; chmod +x "$F"
  gio set -t string "$F" metadata::xfce-exe-checksum "$(sha256sum "$F" | cut -d' ' -f1)"
fi
X
chmod +x $S/first-login.sh
cat > /etc/xdg/autostart/patates-first-login.desktop <<X
[Desktop Entry]
Type=Application
Name=Patates setup
Exec=/usr/share/patates/first-login.sh
OnlyShowIn=XFCE;
NoDisplay=true
X
cat > $S/install-patates.desktop <<X
[Desktop Entry]
Type=Application
Name=Install Patates
Comment=Install Patates to your disk
Exec=sudo -E calamares
Icon=/usr/share/patates/logo.png
Terminal=false
Categories=System;
X
rm -f /usr/share/applications/calamares.desktop

# greeter
mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
cat > /etc/lightdm/lightdm-gtk-greeter.conf.d/99-patates.conf <<X
[greeter]
background=$S/wallpaper.png
theme-name=Arc-Dark
icon-theme-name=Papirus-Dark
X

# calamares
C=/etc/calamares; mkdir -p $C/modules $C/branding/patates
cat > $C/settings.conf <<X
---
modules-search: [ local ]
instances:
- id: cleanup
  module: shellprocess
  config: shellprocess-cleanup.conf
sequence:
- show: [ welcome, locale, keyboard, partition, users, summary ]
- exec:
  - partition
  - mount
  - unpackfs
  - machineid
  - fstab
  - locale
  - keyboard
  - localecfg
  - users
  - displaymanager
  - networkcfg
  - hwclock
  - services-systemd
  - packages
  - shellprocess@cleanup
  - initramfs
  - grubcfg
  - bootloader
  - umount
- show: [ finished ]
branding: patates
prompt-install: true
dont-chroot: false
X
M=$C/modules
cat > $M/welcome.conf <<X
---
showSupportUrl: false
showKnownIssuesUrl: false
showReleaseNotesUrl: false
requirements:
  requiredStorage: 15
  requiredRam: 1.5
  check: [ storage, ram, power, root ]
  required: [ storage, ram, root ]
X
cat > $M/locale.conf <<X
---
region: "Europe"
zone: "Istanbul"
X
cat > $M/partition.conf <<X
---
efi:
  mountPoint: "/boot/efi"
  recommendedSize: 512MiB
userSwapChoices: [ none, file ]
initialSwapChoice: file
defaultFileSystemType: "ext4"
availableFileSystemTypes: [ "ext4", "btrfs" ]
enableLuksAutomatedPartitioning: false
X
cat > $M/unpackfs.conf <<X
---
unpack:
  - source: "/cdrom/casper/filesystem.squashfs"
    sourcefs: "squashfs"
    destination: ""
X
cat > $M/users.conf <<X
---
defaultGroups: [ adm, cdrom, dip, plugdev, users, audio, video, netdev ]
sudoersGroup: sudo
setRootPassword: false
doAutologin: false
user:
  shell: /bin/bash
passwordRequirements:
  minLength: 1
allowWeakPasswords: true
allowWeakPasswordsDefault: true
hostname:
  location: EtcFile
  writeHostsFile: true
X
cat > $M/displaymanager.conf <<X
---
displaymanagers: [ lightdm ]
defaultDesktopEnvironment:
  executable: "startxfce4"
  desktopFile: "xfce"
basicSetup: false
X
cat > $M/services-systemd.conf <<X
---
units:
  - name: "NetworkManager.service"
    action: "enable"
    mandatory: false
X
cat > $M/packages.conf <<X
---
backend: apt
update_db: false
update_system: false
operations:
  - try_remove: [ casper, calamares ]
X
cat > $M/shellprocess-cleanup.conf <<X
---
dontChroot: false
timeout: 120
script:
  - "-rm -f /etc/xdg/autostart/patates-first-login.desktop.live /usr/share/patates/install-patates.desktop"
  - "-rm -rf /etc/calamares"
X
cat > $M/initramfs.conf <<X
---
kernel: "all"
X
cat > $M/grubcfg.conf <<X
---
overwrite: false
keepDistributor: true
defaults:
  GRUB_TIMEOUT: 5
  GRUB_DEFAULT: "saved"
  GRUB_DISABLE_SUBMENU: true
  GRUB_DISABLE_RECOVERY: true
  GRUB_DISABLE_OS_PROBER: false
X
cat > $M/bootloader.conf <<X
---
efiBootLoader: "grub"
kernelSearchPath: "/boot"
grubInstall: "grub-install"
grubMkconfig: "grub-mkconfig"
grubCfg: "/boot/grub/grub.cfg"
grubProbe: "grub-probe"
efiBootMgr: "efibootmgr"
efiBootloaderId: "Patates"
installEFIFallback: true
X
cat > $M/finished.conf <<X
---
restartNowMode: user-unchecked
restartNowCommand: "systemctl reboot"
X
B=$C/branding/patates
cat > $B/branding.desc <<X
---
componentName: patates
welcomeStyleCalamares: false
strings:
  productName:         Patates
  shortProductName:    Patates
  version:             1.0
  shortVersion:        1.0
  versionedName:       Patates 1.0
  shortVersionedName:  Patates 1.0
  bootloaderEntryName: Patates
images:
  productLogo:    "logo.png"
  productIcon:    "logo.png"
  productWelcome: "logo.png"
slideshow: "show.qml"
slideshowAPI: 2
style:
  SidebarBackground:        "#3b2a1a"
  SidebarText:              "#f6e7c1"
  SidebarTextCurrent:       "#3b2a1a"
  SidebarBackgroundCurrent: "#e8b44c"
X
cat > $B/show.qml <<X
import QtQuick 2.0
import calamares.slideshow 1.0
Presentation {
    Slide {
        Rectangle { anchors.fill: parent; color: "#3b2a1a" }
        Text {
            anchors.centerIn: parent; color: "#f6e7c1"; font.pixelSize: 28
            horizontalAlignment: Text.AlignHCenter
            text: "Patates is being planted...\n\nThis takes a few minutes."
        }
    }
}
X
