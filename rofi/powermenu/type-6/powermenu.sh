#!/usr/bin/env bash
# Menu de energia — tema automaton.
# Referências: "Rofi energia.png" (style-1.rasi) e "Rofi confirmação.png" (confirm.rasi).
# Versões anteriores: powermenu.sh.automaton-v1 (adi1090x type-6).

set -u

dir="$HOME/.config/rofi/powermenu/type-6"

# Ícones de contorno (Nerd Font): cadeado, lua, saída, recarregar, energia
icon_lock=$''
icon_suspend=$''
icon_logout=$''
icon_reboot=$''
icon_shutdown=$'\U000F0425'

entry() {
	printf "<span font_family='JetBrainsMono Nerd Font Propo' size='46pt'>%s</span>\n<span font_family='JetBrainsMono Nerd Font' size='12pt' rise='-16pt'>%s</span>" "$1" "$2"
}

menu() {
	{
		entry "$icon_lock" "Bloquear"; printf '|'
		entry "$icon_suspend" "Suspender"; printf '|'
		entry "$icon_logout" "Sair"; printf '|'
		entry "$icon_reboot" "Reiniciar"; printf '|'
		entry "$icon_shutdown" "Desligar"
	} | rofi -dmenu -sep '|' -eh 2 -markup-rows -no-custom -format i \
		-theme "$dir/style-1.rasi"
}

# confirm "Título" "Subtítulo" "Ação" → 0 se confirmado
confirm() {
	local chosen
	chosen="$(printf '■  Cancelar\n<b>■  %s</b>' "$3" |
		rofi -dmenu -markup-rows -no-custom -format i -u 1 -selected-row 0 \
			-p "$1" -mesg "$2" \
			-theme "$dir/confirm.rasi")" || return 1
	[[ "$chosen" == "1" ]]
}

lock() {
	if command -v betterlockscreen >/dev/null 2>&1; then
		betterlockscreen -l dim
	elif command -v i3lock >/dev/null 2>&1; then
		i3lock -c d1cdb7
	fi
}

case "$(menu)" in
	0) lock ;;
	1)
		lock &
		sleep 1
		systemctl suspend
		;;
	2)
		confirm "Sair da sessão?" "As janelas abertas serão fechadas." "Sair" && bspc quit
		;;
	3)
		confirm "Reiniciar o computador?" "Os programas abertos serão fechados." "Reiniciar" && systemctl reboot
		;;
	4)
		confirm "Desligar o computador?" "Os programas abertos serão fechados." "Desligar" && systemctl poweroff
		;;
esac
