#!/bin/sh
# ~/.xinitrc - sessao do cwm no OpenBSD (startx; o ~/.xsession do xenodm le este arquivo)
# O cwm nao tem autostart: o que sobe com a sessao fica aqui.

# barramento D-Bus da sessao (dunst e copyq precisam dele)
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null; then
	eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi

# cores do X (xterm, xclock...) e fundo: o seu ~/.fehbg, a foto do pacote
# fundo (~/.local/share/fundos/fundo.jpg) com o feh, ou a cor lisa Tango
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"
fundo="$HOME/.local/share/fundos/fundo.jpg"
if [ -x "$HOME/.fehbg" ]; then
	"$HOME/.fehbg"
elif [ -f "$fundo" ] && command -v feh >/dev/null; then
	feh --no-fehbg --bg-fill "$fundo"
else
	xsetroot -solid "#2e3436"
fi

# notificacoes e area de transferencia
command -v dunst >/dev/null && dunst &
if command -v copyq >/dev/null; then
	copyq &
	# tema Tango: aplicado a cada login, depois que o servidor do copyq sobe
	[ -f "$HOME/.config/copyq/tango.ini" ] &&
		(sleep 3; copyq loadTheme "$HOME/.config/copyq/tango.ini") >/dev/null 2>&1 &
fi

# bloqueio apos 5 min parado; -no desliga o bloqueio pelo canto da tela
[ -x /usr/local/bin/i3lock ] && xidle -no -timeout 300 -program "/usr/local/bin/i3lock -c 2e3436" &

exec cwm
