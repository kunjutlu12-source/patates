#!/bin/sh
grep -q boot=casper /proc/cmdline && exit 0
sleep 30
v=$(potato-update --check) || exit 0
zenity --question --title="Potato Update" --width=320 --text="Potato $v is available. Update now?" \
  && exec xfce4-terminal --title="Potato Update" --hold -e "potato-update"
