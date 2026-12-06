#!/bin/sh
# ~/.xinitrc - sessao do IceWM no OpenBSD (startx; o ~/.xsession do xenodm le este arquivo)
# Sessao nativa: o icewm-session sobe o icewm, o icewmbg (fundo) e roda o
# ~/.icewm/startup (dunst, CopyQ); ao sair, roda o ~/.icewm/shutdown.

# barramento D-Bus da sessao (dunst e copyq precisam dele)
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null; then
	eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi

# cores do X (xterm, xclock...)
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"

exec icewm-session
