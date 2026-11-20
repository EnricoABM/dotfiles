#!/usr/bin/env bash

# Encerra qualquer instância anterior da Polybar
polybar-msg cmd quit 2>/dev/null || killall -q polybar

# Aguarda por até cinco segundos para evitar travar a inicialização
attempt=0
while pgrep -u "$UID" -x polybar >/dev/null && [ "$attempt" -lt 10 ]; do
  sleep 0.5
  attempt=$((attempt + 1))
done

# Detecta os monitores e lança uma barra para cada um
if type "xrandr" > /dev/null; then
  for m in $(polybar -m | cut -d ":" -f 1); do
    MONITOR=$m polybar --reload superior &
  done
else
  polybar --reload superior &
fi
