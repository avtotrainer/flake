#!/usr/bin/env bash
# Waybar network → click: Wi-Fi წერტილის არჩევა rofi-ით

nmcli dev wifi rescan 2>/dev/null

# IN-USE:SSID:SECURITY:SIGNAL → "* SSID  (50%, WPA2)"; ცარიელი/დუბლიკატი SSID-ები იფილტრება
list=$(nmcli -t -f IN-USE,SSID,SECURITY,SIGNAL dev wifi list |
  awk -F: '$2 != "" && !seen[$2]++ {
    mark = ($1 == "*") ? "* " : "  ";
    sec  = ($3 == "" || $3 == "--") ? "open" : $3;
    printf "%s%s  (%s%%, %s)\n", mark, $2, $4, sec
  }')

chosen=$(printf '%s\n' "$list" | rofi -dmenu -i -p "Wi-Fi")
[ -z "$chosen" ] && exit 0

# "* SSID  (..)" → "SSID"
ssid=$(printf '%s' "$chosen" | sed -E 's/^[* ] //; s/  \([^)]*\)$//')

# შენახული პროფილი არსებობს → პაროლის გარეშე
if nmcli -t -f NAME con show | grep -Fxq "$ssid"; then
  nmcli con up id "$ssid" && exit 0
fi

if printf '%s' "$chosen" | grep -q ', open)$'; then
  nmcli dev wifi connect "$ssid"
else
  pass=$(rofi -dmenu -password -p "Password for $ssid" </dev/null)
  [ -z "$pass" ] && exit 0
  nmcli dev wifi connect "$ssid" password "$pass"
fi
