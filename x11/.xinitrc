#!/bin/sh
# ~/.xinitrc - i3 session on OpenBSD (startx; xenodm's ~/.xsession reads this file)
# dunst and copyq start from the exec lines in ~/.config/i3/config.
# Every optional program is guarded: if it is missing, the session starts anyway.

# session D-Bus bus (dunst and copyq need it)
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ] && command -v dbus-launch >/dev/null; then
	eval "$(dbus-launch --sh-syntax --exit-with-session)"
fi

# X colors (xterm, xclock...)
[ -f "$HOME/.Xresources" ] && xrdb -merge "$HOME/.Xresources"

# wallpaper: the ~/.fehbg that feh writes when you pick one (feh --bg-fill image);
# without it, ~/.wallpaper.png (feh writes ~/.fehbg then); with neither, plain gray
if command -v feh >/dev/null && [ -f "$HOME/.fehbg" ]; then
	sh "$HOME/.fehbg"
elif command -v feh >/dev/null && [ -f "$HOME/.wallpaper.png" ]; then
	feh --bg-fill "$HOME/.wallpaper.png"
else
	xsetroot -solid "#262626"
fi

# lock after 5 idle minutes; -no turns off locking from the screen corner
[ -x /usr/local/bin/i3lock ] && xidle -no -timeout 300 -program "/usr/local/bin/i3lock -c 262626" &

exec i3
