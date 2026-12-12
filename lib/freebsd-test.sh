#!/bin/sh
# lib/freebsd-test.sh - stress test of the FreeBSD package lists, run on FreeBSD as your user
#   sh lib/freebsd-test.sh [cwm|i3|dwm ...]     (default: all three)
# Stages, per WM:  1 names exist   2 dependencies resolve (pkg install -n)   3 install
#                  4 binaries run (--version/-v or exist)   5 dwm and st build   6 session starts under Xvfb
# It installs packages with sudo (that is the point of the test). It never touches /etc.
# Output: PASS/FAIL lines and a final count. Paste the FAIL lines back to fix the lists.

[ "$(uname -s)" = FreeBSD ] || { echo "run this on FreeBSD" >&2; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd -P)
REPO=$(dirname "$HERE")
warn() { :; }
run() { "$@"; }
FAILS=0
pass() { printf 'PASS  %s\n' "$*"; }
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }

WMS=${*:-cwm i3 dwm}
for WM in $WMS; do
	echo "=== $WM ==="
	. "$HERE/freebsd.sh"
	ALL="$P_WM $P_SESSION $P_FONTS $P_THEME $P_APPS $P_EXTRAS"

	# 1. names
	EXIST=""
	for p in $ALL; do
		if [ -n "$(pkg search -q -x "^${p}-[0-9]" 2>/dev/null)" ]; then EXIST="$EXIST $p"; else fail "1 name not found: $p"; fi
	done

	# 2. dependencies resolve, nothing installed yet
	# shellcheck disable=SC2086
	if sudo pkg install -n -y $EXIST >/dev/null 2>&1; then pass "2 dependencies resolve"; else fail "2 pkg install -n failed (conflict or missing dependency)"; fi

	# 3. install, one by one so that one failure does not hide the others
	for p in $EXIST; do
		if pkg info -e "$p" >/dev/null 2>&1 || sudo pkg install -y "$p" >/dev/null 2>&1; then :; else fail "3 install: $p"; fi
	done
	pass "3 install stage finished"
	pkg check -s >/dev/null 2>&1 && pass "3 pkg check -s (checksums)" || fail "3 pkg check -s reported problems"

	# 4. binaries
	# from the packages in lib/freebsd.sh (startx: xinit; notify-send: libnotify; dbus-launch: dbus)
	for b in stow git dbus-launch dunst notify-send copyq xclip i3lock scrot feh xdg-open xdg-user-dirs-update \
	    startx Xorg xterm xsetroot xprop xrdb xset xss-lock firefox cmus htop mpv zathura pcmanfm nsxiv libreoffice mixertui vim fastfetch curl; do
		command -v "$b" >/dev/null 2>&1 && pass "4 binary: $b" || fail "4 binary missing: $b"
	done
	# py-ranger is a concurrent Python port: bin/ranger-3.x, plus bin/ranger for the default Python
	# TODO(freebsd): unverified which of the two names the package installs
	if command -v ranger >/dev/null 2>&1 || ls /usr/local/bin/ranger-3.* >/dev/null 2>&1; then
		pass "4 binary: ranger"
	else
		fail "4 binary missing: ranger"
	fi
	# base tools the bin/ helpers use instead of sndioctl and xbacklight
	for b in mixer backlight; do
		command -v "$b" >/dev/null 2>&1 && pass "4 base: $b" || fail "4 base tool missing: $b"
	done
	case "$WM" in
	cwm) command -v cwm >/dev/null || fail "4 cwm missing" ;;
	i3)  command -v i3 >/dev/null && i3 --version >/dev/null 2>&1 && pass "4 i3 runs" || fail "4 i3" ;;
	dwm) command -v dmenu >/dev/null && pass "4 dmenu" || fail "4 dmenu" ;;
	esac

	# 5. dwm and st build from src/ (FreeBSD make is BSD make, like OpenBSD's)
	if [ "$WM" = dwm ]; then
		for prog in dwm st; do
			if make -C "$REPO/src/$prog" clean all >/tmp/wmi-build-$prog.log 2>&1; then pass "5 build $prog"; else fail "5 build $prog (log: /tmp/wmi-build-$prog.log)"; fi
			make -C "$REPO/src/$prog" clean >/dev/null 2>&1
		done
	fi

	# 6. the WM stays alive for 5 seconds on a virtual X server
	if command -v Xvfb >/dev/null; then
		Xvfb :99 -screen 0 1280x800x24 >/dev/null 2>&1 &
		XPID=$!; sleep 2
		prog=$WM; [ "$WM" = dwm ] && prog="$REPO/src/dwm/dwm"
		if [ "$WM" = dwm ]; then make -C "$REPO/src/dwm" all >/dev/null 2>&1; fi
		if command -v "$prog" >/dev/null 2>&1 || [ -x "$prog" ]; then
			DISPLAY=:99 "$prog" >/dev/null 2>&1 &
			WPID=$!; sleep 5
			kill -0 "$WPID" 2>/dev/null && pass "6 $WM stays alive 5 s under Xvfb" || fail "6 $WM exited early under Xvfb"
			kill "$WPID" 2>/dev/null
		else
			fail "6 $WM binary not found to start"
		fi
		kill "$XPID" 2>/dev/null
		[ "$WM" = dwm ] && make -C "$REPO/src/dwm" clean >/dev/null 2>&1
	else
		# xorg-vfbserver is the xvfb flavor of x11-servers/xorg-server (the old port was merged in 2022)
		fail "6 Xvfb missing: sudo pkg install xorg-vfbserver, then run again"
	fi
done
echo "=== done: $FAILS FAIL ==="
[ "$FAILS" -eq 0 ]
