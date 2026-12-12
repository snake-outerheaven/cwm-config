# lib/freebsd.sh - FreeBSD part of install.sh (sourced, not run)
# EXPERIMENTAL. Package names checked against the ports tree (freshports.org / cgit.freebsd.org)
# in 2026-12, not yet on a FreeBSD 15 system: run `sh lib/freebsd-check.sh` there first.
# What differs from OpenBSD and has to be done by hand in /etc is in README.md (FreeBSD section).
#
# OpenBSD base -> FreeBSD:   xterm, xsetroot, xprop, xrdb, xset, cwm: packages here
#                            xidle: xss-lock (+ xset), see bin/.local/bin/wmi-idle-lock
#                            sndioctl: mixer(8) (base), xbacklight: backlight(8) (base), see bin/
#                            xenodm: startx (xinit, pulled in by xorg)
#                            lsblk: no package; geom(8)/gpart(8) are in base

OS_NAME=FreeBSD

# i3lock-color installs bin/i3lock (x11/i3lock-color; it conflicts with deskutils/i3lock)
# xorg = xorg-server + xinit + xauth + xf86-input-libinput + xf86-video-vesa
# drm-kmod: metaport for the amdgpu/i915/radeonkms kernel modules; loading them needs /etc (README)
P_SESSION="stow git dbus dunst libnotify copyq xclip i3lock-color scrot feh xdg-utils xdg-user-dirs xorg xinit drm-kmod xterm xsetroot xprop xrdb xset xss-lock"
# noto-sc: Noto Sans/Serif CJK (the SC fonts carry the Japanese and Korean glyphs too)
P_FONTS="gofont-ttf noto-basic noto-sc noto-emoji"
P_THEME="gnome-themes-extra papirus-icon-theme"
# ranger is a Python port: its name follows the default Python (3.12 since 2026-06-24);
# if `pkg search` does not find it, `pkg install sysutils/py-ranger` takes the origin instead
# desktop apps: office suite and sound mixer (TUI); ranger and feh already cover files and images
# Portuguese for LibreOffice is a separate package: pkg search libreoffice | grep pt_BR
P_APPS="firefox py312-ranger cmus htop mpv zathura zathura-pdf-mupdf libreoffice mixertui"
P_EXTRAS="vim fastfetch curl"
case "$WM" in
i3)  P_WM="i3 i3status dmenu" ;;
dwm) P_WM="dmenu" ;;
cwm) P_WM="cwm" ;;
esac

os_checks() {
	warn "FreeBSD support is experimental: package names are checked in the ports tree, not on a system yet"
	command -v sudo >/dev/null || { warn "sudo is missing: pkg install sudo and allow the wheel group with visudo (README)"; exit 1; }
}

pkg_installed() {
	pkg info -e "$1" >/dev/null 2>&1
}

pkg_install() {
	run sudo pkg install -y "$@"
}
