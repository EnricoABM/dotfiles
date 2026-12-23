#!/usr/bin/env bash

set -u

readonly theme="$HOME/.config/rofi/launchers/type-7/style-8"

if ! command -v greenclip >/dev/null 2>&1; then
  notify-send -u critical "Clipboard" "greenclip não está instalado (yay -S rofi-greenclip)"
  exit 1
fi

case "${1:-}" in
  clear)
    greenclip clear
    notify-send \
      -h string:x-canonical-private-synchronous:clipboard \
      "Clipboard" "Histórico limpo"
    ;;
  *)
    pgrep -x greenclip >/dev/null || { greenclip daemon & disown; }
    rofi -modi "clipboard:greenclip print" -show clipboard \
      -run-command '{cmd}' \
      -theme "$theme" \
      -theme-str 'configuration { display-clipboard: "Área de transferência"; }' \
      -theme-str 'mode-switcher { enabled: false; } textbox-legenda { content: "■ Colar"; }' \
      -theme-str $'textbox-atalhos { content: "↑ ↓ <span color=\x27#4E4B42\x27>mover</span>     <b>Enter</b> <span color=\x27#4E4B42\x27>colar</span>     <b>Esc</b> <span color=\x27#4E4B42\x27>fechar</span>"; }'
    ;;
esac
