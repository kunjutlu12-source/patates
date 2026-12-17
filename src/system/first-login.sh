#!/bin/sh
W=/usr/share/potato/wallpaper.png
if [ ! -e "$HOME/.config/.potato-wallpaper" ]; then
  sleep 4
  for m in $(xrandr | awk '/ connected/{print $1}'); do
    for w in 0 1 2 3; do
      p=/backdrop/screen0/monitor$m/workspace$w
      xfconf-query -c xfce4-desktop -p $p/last-image -n -t string -s $W
      xfconf-query -c xfce4-desktop -p $p/image-style -n -t int -s 5
    done
  done
  xfdesktop --reload
  touch "$HOME/.config/.potato-wallpaper"
fi
if grep -q boot=casper /proc/cmdline; then
  S=/usr/share/potato-installer/install-potato.desktop
  [ -f "$S" ] || exit 0
  D=$(xdg-user-dir DESKTOP); mkdir -p "$D"
  F="$D/install-potato.desktop"
  cp "$S" "$F"; chmod +x "$F"
  gio set -t string "$F" metadata::xfce-exe-checksum "$(sha256sum "$F" | cut -d' ' -f1)"
fi
