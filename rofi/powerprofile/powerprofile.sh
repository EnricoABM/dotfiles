#!/usr/bin/env bash

set -u

readonly profile_cmd=(/usr/bin/python3 /usr/bin/powerprofilesctl)
readonly theme="$HOME/.config/rofi/powerprofile/style.rasi"

readonly economy="■  Economia"
readonly balanced="■  Balanceado"
readonly performance="■  Desempenho"

current="$("${profile_cmd[@]}" get 2>/dev/null || printf 'unknown')"
case "$current" in
  power-saver)
    current_label="Economia"
    ;;
  balanced)
    current_label="Balanceado"
    ;;
  performance)
    current_label="Desempenho"
    ;;
  *)
    current_label="Indisponível"
    ;;
esac

chosen="$(printf '%s\n' "$economy" "$balanced" "$performance" | rofi -dmenu -no-custom \
  -p "Perfil de energia" \
  -mesg "Perfil atual: $current_label" \
  -theme "$theme")" || exit 0

case "$chosen" in
  "$economy")
    profile="power-saver"
    label="Economia"
    ;;
  "$balanced")
    profile="balanced"
    label="Balanceado"
    ;;
  "$performance")
    profile="performance"
    label="Desempenho"
    ;;
  *)
    exit 0
    ;;
esac

if "${profile_cmd[@]}" set "$profile"; then
  notify-send \
    -h string:x-canonical-private-synchronous:power-profile \
    "Perfil de energia" "$label"
else
  notify-send -u critical "Perfil de energia" "Não foi possível ativar $label"
fi
