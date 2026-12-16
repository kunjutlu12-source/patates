#!/bin/bash
# run a command inside the rootfs with private mounts
exec unshare -m bash -c '
R=/build/root
mount -t proc proc $R/proc; mount --rbind /sys $R/sys; mount --rbind /dev $R/dev; mount -t tmpfs tmpfs $R/run
mkdir -p $R/run/systemd/resolve
mv $R/etc/resolv.conf $R/etc/resolv.conf.real 2>/dev/null; cp -L /etc/resolv.conf $R/etc/resolv.conf
chroot $R "$@"; rc=$?
rm -f $R/etc/resolv.conf; mv $R/etc/resolv.conf.real $R/etc/resolv.conf 2>/dev/null
exit $rc
' _ "$@"
