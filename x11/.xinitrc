#!/bin/sh
# ~/.xinitrc - X session on OpenBSD and FreeBSD (startx; xenodm's ~/.xsession reads this file)
# Shared by both window managers: everything that starts with the session lives here,
# and the last line runs the one chosen with `sh install.sh cwm|i3|dwm`.
# Every optional program is guarded: if it is missing, the session starts anyway.

# dwm and st are built into ~/.local/bin by install.sh (dwm-status and the wmi-* helpers are stowed there)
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
	xsetroot -solid "#282828"
fi

# notifications and clipboard
command -v dunst >/dev/null && dunst &
command -v copyq >/dev/null && copyq &

# lock after 5 idle minutes: xidle on OpenBSD, xss-lock on FreeBSD (see wmi-idle-lock)
command -v wmi-idle-lock >/dev/null && wmi-idle-lock &

# window manager: written by install.sh; cwm (in base) if unset or not installed
conf=${XDG_CONFIG_HOME:-$HOME/.config}
wm=$(cat "$conf/wm-installer/wm" 2>/dev/null || cat "$conf/cwm-config/wm" 2>/dev/null)
case "$wm" in
i3|dwm) command -v "$wm" >/dev/null || wm=cwm ;;
*)      wm=cwm ;;
esac
exec "$wm"
