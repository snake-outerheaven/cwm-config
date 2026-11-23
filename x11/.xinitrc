#!/bin/sh
# ~/.xinitrc - sessao do cwm no OpenBSD (startx; o ~/.xsession do xenodm le este arquivo)
# O cwm nao tem autostart: o que sobe com a sessao fica aqui.
# Todo programa opcional tem guarda: se faltar, a sessao sobe do mesmo jeito.

# barramento D-Bus da sessao (dunst e copyq precisam dele)
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null; then
	eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi

# cores do X (xterm, xclock...)
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"

# fundo: ~/.wallpaper.png com o feh (--no-fehbg: nao grava o ~/.fehbg), ou cinza liso
if command -v feh >/dev/null && [ -f "$HOME/.wallpaper.png" ]; then
	feh --no-fehbg --bg-fill "$HOME/.wallpaper.png"
else
	xsetroot -solid "#262626"
fi

# notificacoes e area de transferencia
command -v dunst >/dev/null && dunst &
command -v copyq >/dev/null && copyq &

# bateria: faixa do xbattmon so se o apm informar carga de 1 a 100% (notebook)
case "$(apm -l 2>/dev/null)" in
[1-9] | [1-9][0-9] | 100) command -v xbattmon >/dev/null && xbattmon & ;;
esac

# bloqueio apos 5 min parado; -no desliga o bloqueio pelo canto da tela
[ -x /usr/local/bin/i3lock ] && xidle -no -timeout 300 -program "/usr/local/bin/i3lock -c 262626" &

exec cwm
