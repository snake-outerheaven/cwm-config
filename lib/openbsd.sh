# lib/openbsd.sh - OpenBSD part of install.sh (sourced, not run)
# Packages are installed with doas pkg_add (names checked on openports.pl).
# cwm, xterm, xidle, xsetroot, xprop, xbacklight and sndioctl are already in base.

OS_NAME=OpenBSD

P_SESSION="stow git dbus dunst libnotify copyq xclip i3lock scrot feh xdg-utils xdg-user-dirs"
P_FONTS="go-fonts noto-fonts noto-cjk noto-emoji"
P_THEME="gnome-themes-extra papirus-icon-theme"
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim fastfetch curl lsblk"
case "$WM" in
i3)  P_WM="i3 i3status dmenu" ;;
dwm) P_WM="dmenu" ;;
cwm) P_WM="" ;;
esac

os_checks() {
	command -v doas >/dev/null || { warn "doas is missing: set up /etc/doas.conf"; exit 1; }
}

# pkg_info -e pattern for a pkg_add name: "name" becomes "name-*" and
# "name--flavor" becomes "name-*-flavor" (e.g. vim--no_x11 -> vim-*-no_x11)
pattern() {
	case "$1" in
	*--?*)	echo "${1%%--*}-*-${1#*--}" ;;
	*)	echo "$1-*" ;;
	esac
}

# pkg_installed NAME: success if the package is already installed
pkg_installed() {
	pkg_info -e "$(pattern "$1")" >/dev/null 2>&1
}

# pkg_install NAME...: install the packages (pkg_add goes on with the others if one fails)
pkg_install() {
	run doas pkg_add "$@"
}
