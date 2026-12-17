#!/bin/bash
set -ex
R=/build/root; I=/build/iso
/build/chroot.sh bash -c 'export LC_ALL=C; update-initramfs -u -k all && apt-get clean && rm -rf /var/lib/apt/lists/* /usr/sbin/policy-rc.d /tmp/* && : > /etc/machine-id && rm -f /var/lib/dbus/machine-id && ln -s /etc/machine-id /var/lib/dbus/machine-id && find /var/log -type f -exec truncate -s0 {} +'
rm -rf $I; mkdir -p $I/casper $I/boot/grub $I/.disk
echo "Potato $VERSION Kumpir - amd64" > $I/.disk/info
mkdir $I/potato; cp /build/debs/*.deb $I/potato/; echo $VERSION > $I/potato/version
K=$(basename $R/boot/vmlinuz-*-generic); V=${K#vmlinuz-}
cp $R/boot/$K $I/casper/vmlinuz; cp $R/boot/initrd.img-$V $I/casper/initrd
chroot $R dpkg-query -W > $I/casper/filesystem.manifest
du -sx --block-size=1 $R | cut -f1 > $I/casper/filesystem.size
mksquashfs $R $I/casper/filesystem.squashfs -noappend -comp xz -b 1M -no-progress
cat > $I/boot/grub/grub.cfg <<G
set default=0
set timeout=10
set color_normal=light-gray/black
set color_highlight=black/yellow
menuentry "Try or Install Potato $VERSION" {
  linux /casper/vmlinuz boot=casper quiet ---
  initrd /casper/initrd
}
menuentry "Potato (safe graphics)" {
  linux /casper/vmlinuz boot=casper nomodeset ---
  initrd /casper/initrd
}
menuentry "Potato (load into RAM, needs 6 GB)" {
  linux /casper/vmlinuz boot=casper toram quiet ---
  initrd /casper/initrd
}
G
(cd $I; find . -type f ! -name md5sum.txt -print0 | xargs -0 md5sum > md5sum.txt)
grub-mkrescue -o /build/Potato-amd64.iso $I -- -volid POTATO
