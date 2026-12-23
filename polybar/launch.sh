#!/usr/bin/env bash

# Encerra qualquer instância anterior da Polybar
polybar-msg cmd quit 2>/dev/null || killall -q polybar

# Aguarda por até cinco segundos para evitar travar a inicialização
attempt=0
while pgrep -u "$UID" -x polybar >/dev/null && [ "$attempt" -lt 10 ]; do
  sleep 0.5
  attempt=$((attempt + 1))
done

# Lança a mesma barra em todos os monitores.
mapfile -t monitors < <(polybar -m)
if [ "${#monitors[@]}" -eq 0 ]; then
  polybar --reload superior &
  exit
fi

for monitor in "${monitors[@]}"; do
  MONITOR="${monitor%%:*}" polybar --reload superior &
done
