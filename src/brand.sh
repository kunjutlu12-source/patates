#!/bin/bash
set -e
export LC_ALL=C
S=/usr/share/potato; mkdir -p $S

# identity
dpkg-divert --add --rename --divert /usr/lib/os-release.ubuntu /usr/lib/os-release
cat > /usr/lib/os-release <<X
PRETTY_NAME="Potato @VERSION@"
NAME="Potato"
VERSION_ID="@VERSION@"
VERSION="@VERSION@"
VERSION_CODENAME=noble
ID=potato
ID_LIKE="ubuntu debian"
UBUNTU_CODENAME=noble
LOGO=potato
X
cat > /etc/lsb-release <<X
DISTRIB_ID=Potato
DISTRIB_RELEASE=@VERSION@
DISTRIB_CODENAME=noble
DISTRIB_DESCRIPTION="Potato @VERSION@"
X
printf 'Potato @VERSION@ \\n \\l\n\n' > /etc/issue
echo potato > /etc/hostname
printf '127.0.0.1 localhost\n127.0.1.1 potato\n::1 localhost ip6-localhost ip6-loopback\n' > /etc/hosts
rm -f /etc/update-motd.d/10-help-text /etc/update-motd.d/50-motd-news
cat > /etc/casper.conf <<X
export USERNAME="potato"
export USERFULLNAME="Potato Live"
export HOST="potato"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="Potato"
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
       P O T A T O
X
printf "alias neofetch='neofetch --ascii /usr/share/potato/ascii.txt --ascii_colors 3'\n" >> /etc/skel/.bashrc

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
cat > $S/install-potato.desktop <<X
[Desktop Entry]
Type=Application
Name=Install Potato
Comment=Install Potato to your disk
Exec=sudo -E calamares
Icon=/usr/share/potato/logo.png
Terminal=false
Categories=System;
X
rm -f /usr/share/applications/calamares.desktop

# greeter
mkdir -p /etc/lightdm/lightdm-gtk-greeter.conf.d
cat > /etc/lightdm/lightdm-gtk-greeter.conf.d/99-potato.conf <<X
[greeter]
background=$S/wallpaper.png
theme-name=Arc-Dark
icon-theme-name=Papirus-Dark
X

# calamares
C=/etc/calamares; mkdir -p $C/modules $C/branding/potato
cat > $C/settings.conf <<X
---
modules-search: [ local, /usr/share/potato-installer/modules ]
instances:
- { id: browser,  module: packagechooser, config: packagechooser-browser.conf }
- { id: potatomc, module: packagechooser, config: packagechooser-potatomc.conf }
- { id: tools,    module: packagechooser, config: packagechooser-tools.conf }
- { id: cleanup,  module: shellprocess,   config: shellprocess-cleanup.conf }
- { id: medium,   module: shellprocess,   config: shellprocess-medium.conf }
sequence:
- show:
  - welcome
  - packagechooser@browser
  - packagechooser@potatomc
  - packagechooser@tools
  - locale
  - keyboard
  - partition
  - users
  - summary
- exec:
  - partition
  - mount
  - shellprocess@medium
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
  - potatoextras
  - shellprocess@cleanup
  - initramfs
  - grubcfg
  - bootloader
  - umount
- show: [ finished ]
branding: potato
prompt-install: true
dont-chroot: false
X
M=$C/modules
cat > $M/mount.conf <<X
---
extraMounts:
  - { device: proc, fs: proc, mountPoint: /proc }
  - { device: sys, fs: sysfs, mountPoint: /sys }
  - { device: /dev, mountPoint: /dev, options: [ bind ] }
  - { device: tmpfs, fs: tmpfs, mountPoint: /run }
  - { device: /run/udev, mountPoint: /run/udev, options: [ bind ] }
  - { device: efivarfs, fs: efivarfs, mountPoint: /sys/firmware/efi/efivars, efi: true }
btrfsSubvolumes:
  - { mountPoint: /, subvolume: /@ }
  - { mountPoint: /home, subvolume: /@home }
mountOptions:
  - { filesystem: default, options: [ defaults ] }
  - { filesystem: efi, options: [ defaults, umask=0077 ] }
  - { filesystem: btrfs, options: [ defaults, "compress=zstd:1" ] }
X
cat > $M/machineid.conf <<X
---
systemd: true
dbus: true
dbus-symlink: true
X
cat > $M/packagechooser-browser.conf <<X
---
mode: required
method: legacy
default: firefox
labels:
  step: "Browser"
items:
  - id: firefox
    name: "Firefox"
    description: "Which browser would you prefer? Firefox, by Mozilla. Downloaded from Mozilla during the install, so connect to the internet."
    screenshot: "/usr/share/potato-installer/img/firefox.png"
  - id: opera
    name: "Opera"
    description: "Which browser would you prefer? Opera. Downloaded from Opera during the install, so connect to the internet."
    screenshot: "/usr/share/potato-installer/img/opera.png"
  - id: chrome
    name: "Google Chrome"
    description: "Which browser would you prefer? Google Chrome. Downloaded from Google during the install, so connect to the internet."
    screenshot: "/usr/share/potato-installer/img/chrome.png"
X
cat > $M/packagechooser-potatomc.conf <<X
---
mode: required
method: legacy
default: yes-potatomc
labels:
  step: "PotatoMC"
items:
  - id: yes-potatomc
    name: "Yes, install PotatoMC"
    description: "Install our free Minecraft launcher PotatoMC? It is based on Prism Launcher. You sign in with the Microsoft account that owns Minecraft."
    screenshot: "/usr/share/potato-installer/img/yes.png"
  - id: no-potatomc
    name: "No thanks"
    description: "PotatoMC will not be installed."
    screenshot: "/usr/share/potato-installer/img/no.png"
X
cat > $M/packagechooser-tools.conf <<X
---
mode: optionalmultiple
method: legacy
labels:
  step: "Tools"
items:
  - id: ""
    name: "Install these tools?"
    description: "Click the ones you want (Ctrl+click for several), or just press Next to skip."
  - id: wine
    name: "Wine"
    description: "Install these tools? Select any you want (Ctrl+click for several), or none. Wine runs Windows programs."
    screenshot: "/usr/share/potato-installer/img/wine.png"
  - id: lutris
    name: "Lutris"
    description: "Install these tools? Select any you want (Ctrl+click for several), or none. Lutris manages and runs games."
    screenshot: "/usr/share/potato-installer/img/lutris.png"
  - id: virtualbox
    name: "VirtualBox"
    description: "Install these tools? Select any you want (Ctrl+click for several), or none. VirtualBox runs virtual machines."
    screenshot: "/usr/share/potato-installer/img/virtualbox.png"
X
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
cat > $M/shellprocess-medium.conf <<'X'
---
# Makes sure the Potato ISO is available at /cdrom before files are copied.
dontChroot: true
timeout: 120
script:
  - "/usr/lib/potato-extras/find-medium"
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
  - "-rm -rf /usr/share/potato-installer"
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
  GRUB_TIMEOUT: 3
  GRUB_TIMEOUT_STYLE: "hidden"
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
efiBootloaderId: "Potato"
installEFIFallback: true
X
cat > $M/finished.conf <<X
---
restartNowMode: user-unchecked
restartNowCommand: "systemctl reboot"
X
B=$C/branding/potato
cat > $B/branding.desc <<X
---
componentName: potato
welcomeStyleCalamares: false
strings:
  productName:         Potato
  shortProductName:    Potato
  version:             @VERSION@
  shortVersion:        @VERSION@
  versionedName:       Potato @VERSION@
  shortVersionedName:  Potato @VERSION@
  bootloaderEntryName: Potato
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
            text: "Potato is being planted...\n\nThis takes a few minutes."
        }
    }
}
X
