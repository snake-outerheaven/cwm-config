#!/bin/sh
# install.sh - installs the complete i3 desktop on OpenBSD
#
#   sh install.sh       install what is missing and apply everything
#   sh install.sh -n    only show what it would do (nothing changes)
#
# Scope: packages (doas pkg_add) and files in your $HOME.
# It does not touch /etc, doas.conf, services, network or firmware: those are yours.

set -u

DRYRUN=0
case "${1:-}" in
"") ;;
-n) DRYRUN=1 ;;
*) printf 'usage: sh install.sh [-n]\n' >&2; exit 2 ;;
esac

# -P: physical path, the same one readlink -f returns further down
REPO=$(cd "$(dirname "$0")" && pwd -P)
BACKUP="$HOME/.i3-backup-$(date +%Y%m%d-%H%M%S)"

msg()  { printf '==> %s\n' "$*"; }
warn() { printf '!!  %s\n' "$*" >&2; }
run() {
	if [ "$DRYRUN" -eq 1 ]; then
		printf '    [dry run] %s\n' "$*"
	else
		"$@"
	fi
}

# ---------------------------------------------------------------------------
# 1. checks
# ---------------------------------------------------------------------------
checks() {
	[ "$(uname -s)" = OpenBSD ] || { warn "this installer is for OpenBSD only"; exit 1; }
	[ "$(id -u)" -ne 0 ] || { warn "run it as your user, not as root"; exit 1; }
	command -v doas >/dev/null || { warn "doas is missing: set up /etc/doas.conf"; exit 1; }
}

# ---------------------------------------------------------------------------
# 2. packages: one program per job (names checked on openports.pl)
#    i3, i3status and dmenu come from pkg_add; xterm, xidle, xsetroot, xprop,
#    xbacklight and sndioctl are already in base
# ---------------------------------------------------------------------------
P_SESSION="i3 i3status dmenu stow git dbus dunst libnotify copyq xclip i3lock scrot feh xdg-utils xdg-user-dirs"
P_FONTS="go-fonts noto-fonts noto-cjk noto-emoji"
P_THEME="gnome-themes-extra papirus-icon-theme"
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim--no_x11 fastfetch curl lsblk"

FAILED=""

# pkg_info -e pattern for a pkg_add name: "name" becomes "name-*" and
# "name--flavor" becomes "name-*-flavor" (e.g. vim--no_x11 -> vim-*-no_x11)
pattern() {
	case "$1" in
	*--?*)	echo "${1%%--*}-*-${1#*--}" ;;
	*)	echo "$1-*" ;;
	esac
}

packages() {
	missing=""
	for p in $P_SESSION $P_FONTS $P_THEME $P_APPS $P_EXTRAS; do
		pkg_info -e "$(pattern "$p")" >/dev/null 2>&1 || missing="$missing $p"
	done
	if [ -z "$missing" ]; then
		msg "packages: all installed"
		return
	fi
	msg "packages to install:$missing"
	# pkg_add goes on with the others if one fails; we check afterwards what was left out
	# shellcheck disable=SC2086 # $missing must become several arguments
	run doas pkg_add $missing || true
	[ "$DRYRUN" -eq 1 ] && return
	for p in $missing; do
		pkg_info -e "$(pattern "$p")" >/dev/null 2>&1 || FAILED="$FAILED $p"
	done
}

# ---------------------------------------------------------------------------
# 3. dotfiles: each folder in the repo is a stow package
#    --no-folding: only files become links; folders stay real in $HOME,
#    so what programs write (history, cache) does not end up inside the repo
# ---------------------------------------------------------------------------
DOTS="i3 x11 dunst copyq gtk tmux cmus mpv zathura"
MOVED=0
MOVEDLIST=""	# files moved to the backup, to undo if stow fails

dotfiles() {
	command -v stow >/dev/null || {
		[ "$DRYRUN" -eq 1 ] && { msg "dotfiles: stow will be installed first"; return; }
		warn "stow is missing: the dotfiles were not applied"; FAILED="$FAILED (dotfiles)"; return
	}
	# a file of yours where a link should go is moved to the backup; nothing is deleted
	for d in $DOTS; do
		for f in $(cd "$REPO/$d" && find . -type f | sed 's|^\./||'); do
			target="$HOME/$f"
			# already a link to the repo (even through a folder, from an old version): leave it
			[ "$(readlink -f "$target" 2>/dev/null)" = "$REPO/$d/$f" ] && continue
			if [ -e "$target" ] || [ -L "$target" ]; then
				msg "backup: ~/$f"
				run mkdir -p "$BACKUP/$(dirname "$f")"
				run mv "$target" "$BACKUP/$f"
				MOVED=$((MOVED + 1))
				MOVEDLIST="$MOVEDLIST $f"
			fi
		done
	done
	msg "dotfiles: $DOTS"
	# shellcheck disable=SC2086 # $DOTS is the list of stow packages
	if [ "$DRYRUN" -eq 1 ]; then
		# with a backup pending, stow -n would report a conflict on what would be moved
		if [ "$MOVED" -eq 0 ]; then
			stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS
		else
			printf '    [dry run] stow --no-folding %s (after the backup)\n' "$DOTS"
		fi
	elif stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS; then
		stow --no-folding -d "$REPO" -t "$HOME" $DOTS || { warn "stow failed"; FAILED="$FAILED (dotfiles)"; }
	else
		# conflict: stow would apply nothing, so put the files back
		warn "stow reported a conflict: nothing was applied, putting your files back"
		for f in $MOVEDLIST; do
			mv "$BACKUP/$f" "$HOME/$f"
		done
		find "$BACKUP" -type d -empty -delete 2>/dev/null
		MOVED=0
		FAILED="$FAILED (dotfiles)"
	fi
}

# ---------------------------------------------------------------------------
# 4. user folders (Documents, Downloads, Pictures...) in the $LANG language
#    xdg-user-dirs-update creates the missing ones and writes
#    ~/.config/user-dirs.dirs; folders that already exist are left alone
# ---------------------------------------------------------------------------
folders() {
	if ! command -v xdg-user-dirs-update >/dev/null; then
		[ "$DRYRUN" -eq 1 ] && { msg "folders: xdg-user-dirs will be installed first"; return; }
		warn "xdg-user-dirs is missing: the user folders were not created"
		FAILED="$FAILED (folders)"
		return
	fi
	msg "user folders: xdg-user-dirs-update"
	run xdg-user-dirs-update || { warn "xdg-user-dirs-update failed"; FAILED="$FAILED (folders)"; }
}

# ---------------------------------------------------------------------------
# summary
# ---------------------------------------------------------------------------
summary() {
	if [ "$MOVED" -gt 0 ] && [ "$DRYRUN" -eq 0 ]; then
		msg "your old files are in $BACKUP"
	fi
	if [ "$DRYRUN" -eq 1 ]; then
		msg "dry run: nothing was changed"
	fi
	if [ -n "$FAILED" ]; then
		warn "not installed:$FAILED (run it again or install by hand)"
		exit 1
	fi
	exit 0
}

checks
packages
dotfiles
folders
summary
