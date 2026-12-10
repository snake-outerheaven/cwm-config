# lib/freebsd.sh - FreeBSD part of install.sh (sourced, not run)
# EXPERIMENTAL: the package names below were NOT checked on a FreeBSD system yet.
# Check each one with `pkg search -x '^name-[0-9]'` before trusting this file.
# Differences from OpenBSD that this branch still has to deal with are in README.md.

OS_NAME=FreeBSD

# On FreeBSD, cwm, xsetroot, xprop and xrdb are packages, not base; xidle does not exist
# (xss-lock is the candidate); sndioctl is replaced by mixer(8) in base.
P_SESSION="stow git dbus dunst libnotify copyq xclip i3lock-color scrot feh xdg-utils xdg-user-dirs xbacklight xsetroot xprop xrdb xss-lock xorg-minimal xinit drm-kmod"
P_FONTS="gofont-ttf noto-basic noto-emoji"   # go and noto confirmed in the ports tree; CJK: noto-jp/noto-kr/noto-sc variants, pick later
P_THEME=""   # TODO: gnome-themes-extra and papirus-icon-theme equivalents
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim fastfetch curl"
case "$WM" in
i3)  P_WM="i3 i3status dmenu" ;;
dwm) P_WM="dmenu" ;;
cwm) P_WM="cwm" ;;
esac

os_checks() {
	warn "FreeBSD support is experimental: package names are not verified yet"
	command -v doas >/dev/null || { warn "doas is missing: pkg install doas and set up /usr/local/etc/doas.conf"; exit 1; }
}

pkg_installed() {
	pkg info -e "$1" >/dev/null 2>&1
}

pkg_install() {
	run doas pkg install -y "$@"
}
