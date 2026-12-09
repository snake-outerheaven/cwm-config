#!/bin/sh
# ~/.xinitrc - X session on OpenBSD (startx; xenodm's ~/.xsession reads this file)
# Shared by both window managers: everything that starts with the session lives here,
# and the last line runs the one chosen with `sh install.sh cwm|i3|dwm`.
# Every optional program is guarded: if it is missing, the session starts anyway.

# dwm and st are built into ~/.local/bin by install.sh (so is dwm-status)
export PATH="$HOME/.local/bin:$PATH"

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

# notifications and clipboard
command -v dunst >/dev/null && dunst &
command -v copyq >/dev/null && copyq &

# lock after 5 idle minutes; -no turns off locking from the screen corner
[ -x /usr/local/bin/i3lock ] && xidle -no -timeout 300 -program "/usr/local/bin/i3lock -c 262626" &

# window manager: written by install.sh; cwm (in base) if unset or not installed
conf=${XDG_CONFIG_HOME:-$HOME/.config}
wm=$(cat "$conf/wm-installer/wm" 2>/dev/null || cat "$conf/cwm-config/wm" 2>/dev/null)
case "$wm" in
i3|dwm) command -v "$wm" >/dev/null || wm=cwm ;;
*)      wm=cwm ;;
esac
exec "$wm"
