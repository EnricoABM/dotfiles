#!/bin/sh
# PERF eco / equil / max — rótulo em tarja, valor em tinta negrito.
profile=$(/usr/bin/python3 /usr/bin/powerprofilesctl get 2>/dev/null)
case "$profile" in
  power-saver) value="eco" ;;
  balanced) value="equil" ;;
  performance) value="max" ;;
  *) value="?" ;;
esac
printf '%%{F#4E4B42}PERF %%{F#3A382F}%%{T2}%s%%{T-}%%{F-}\n' "$value"
