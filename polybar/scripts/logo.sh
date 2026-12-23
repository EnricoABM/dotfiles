#!/usr/bin/env bash
# Bloco □ da polybar: invertido (tarja/papel-alto) quando a área de trabalho focada
# está vazia; apagado (papel/linha) quando há janelas. Segue os eventos do bspwm.
icon=$'\U000F0763'

render() {
  if [ -z "$(bspc query -N -n '.window' -d focused 2>/dev/null)" ]; then
    printf '%%{B#4E4B42}%%{F#DEDAC8}%%{O14}%%{T3}%s%%{T-}%%{O14}%%{F-}%%{B-}\n' "$icon"
  else
    printf '%%{F#8E8A78}%%{O14}%%{T3}%s%%{T-}%%{O14}%%{F-}\n' "$icon"
  fi
}

render
bspc subscribe desktop_focus node_add node_remove node_transfer node_flag node_state 2>/dev/null |
  while read -r _; do render; done
