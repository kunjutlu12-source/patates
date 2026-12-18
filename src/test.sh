#!/bin/bash
# Tests the built system (in throwaway overlays) before anything is published. Run as root.
set -euo pipefail
W=/build/test
runin() { # name, script
  rm -rf $W; mkdir -p $W/{up,work,m}
  unshare -m bash -c '
    set -e; R=/build/test/m
    mount -t overlay overlay -o lowerdir=/build/root,upperdir=/build/test/up,workdir=/build/test/work $R
    mount -t proc proc $R/proc; mount --rbind /sys $R/sys; mount --rbind /dev $R/dev; mount -t tmpfs tmpfs $R/run
    rm -f $R/etc/resolv.conf; cp -L /etc/resolv.conf $R/etc/resolv.conf
    printf "#!/bin/sh\nexit 101\n" > $R/usr/sbin/policy-rc.d; chmod +x $R/usr/sbin/policy-rc.d
    chroot $R bash -ec "$1"
  ' _ "$2"
  echo "PASS: $1"
}
extras() { # choice, command that must exist afterwards
  runin "$1" "mkdir -p /var/lib/potato; echo $1 > /var/lib/potato/choices; /usr/lib/potato-extras/run
    if [ -s /var/lib/potato/choices ]; then echo 'FAILED to install $1'; exit 1; fi
    $2"
}
extras firefox "dpkg-query -W -f='\${Version}\n' firefox | grep -v snap"
extras chrome  "command -v google-chrome-stable"
extras opera   "command -v opera"
extras no-potatomc "! command -v potatomc"
runin potatomc-starts '
  apt-get update -qq; DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xvfb xauth >/dev/null
  useradd -m tester
  rc=0; su tester -c "timeout 45 xvfb-run -a potatomc" > /tmp/mc.log 2>&1 || rc=$?
  tail -40 /tmp/mc.log
  [ $rc = 124 ] || { echo "PotatoMC exited by itself (code $rc)"; exit 1; }
  D=/home/tester/.local/share/PotatoMC
  test -s $D/catpacks/potato.png
  grep -q "^BackgroundCat=potato" $D/prismlauncher.cfg
'
# regression test: a .disk/info on the ISO makes casper run apt-cdrom and fail
if xorriso -indev /build/Potato-amd64.iso -find /.disk/info 2>/dev/null | grep -q info; then echo "FAIL: ISO contains .disk/info"; exit 1; fi
echo "PASS: no apt-cdrom trigger on ISO"

runin xfce-default-session '
  cat /etc/lightdm/lightdm.conf.d/*.conf | grep -E "^(user-session|autologin-session)" | sort | uniq -c
  v=$(lightdm --show-config 2>/dev/null | grep -E "user-session|autologin-session" | grep -v xfce || true)
  [ -z "$v" ] || { echo "Wrong default session: $v"; exit 1; }
  lightdm --show-config 2>/dev/null | grep -q "user-session=xfce"
'
