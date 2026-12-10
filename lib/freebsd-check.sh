#!/bin/sh
# lib/freebsd-check.sh - run on FreeBSD: tells which package names in lib/freebsd.sh do not exist
#   sh lib/freebsd-check.sh        (needs `pkg update` done once; no root needed)
# It changes nothing. Paste the "MISSING" lines back to fix the lists.

[ "$(uname -s)" = FreeBSD ] || { echo "run this on FreeBSD" >&2; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd -P)
warn() { :; }
run() { :; }
missing=0
for WM in cwm i3 dwm; do
	. "$HERE/freebsd.sh"
	for p in $P_WM $P_SESSION $P_FONTS $P_THEME $P_APPS $P_EXTRAS; do
		echo "$p"
	done
done | sort -u | while read -r p; do
	if pkg search -q -x "^${p}-[0-9]" >/dev/null 2>&1 && [ -n "$(pkg search -q -x "^${p}-[0-9]" 2>/dev/null)" ]; then
		echo "ok       $p"
	else
		echo "MISSING  $p"
	fi
done
