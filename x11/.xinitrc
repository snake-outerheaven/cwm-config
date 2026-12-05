#!/bin/sh
# ~/.xinitrc - sessao do IceWM no OpenBSD (startx; o ~/.xsession do xenodm le este arquivo)
# O que sobe com a sessao fica aqui (o IceWM roda sem o icewmbg: o fundo e do feh).
# Todo programa opcional tem guarda: se faltar, a sessao sobe do mesmo jeito.

# barramento D-Bus da sessao (dunst e copyq precisam dele)
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null; then
	eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi

# cores do X (xterm, xclock...)
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"

# fundo: o ~/.fehbg que o feh grava ao escolher um wallpaper (feh --bg-fill imagem);
# sem ele, ~/.wallpaper.png (o feh grava o ~/.fehbg nessa hora); sem nada, cinza liso
if command -v feh >/dev/null && [ -f "$HOME/.fehbg" ]; then
	sh "$HOME/.fehbg"
elif command -v feh >/dev/null && [ -f "$HOME/.wallpaper.png" ]; then
	feh --bg-fill "$HOME/.wallpaper.png"
else
	xsetroot -solid "#262626"
fi

# notificacoes e area de transferencia
command -v dunst >/dev/null && dunst &
command -v copyq >/dev/null && copyq &

# bloqueio apos 5 min parado; -no desliga o bloqueio pelo canto da tela
[ -x /usr/local/bin/i3lock ] && xidle -no -timeout 300 -program "/usr/local/bin/i3lock -c 262626" &

exec icewm
