#!/bin/sh
# pkg.sh - so instala pacotes (doas pkg_add). Nao aplica config, nao cria links,
# nao mexe em $HOME nem em /etc. A config voce aplica a mao com stow.
#   ./pkg.sh      essenciais
#   ./pkg.sh -a   essenciais + opcionais
set -e

base="stow git dmenu dunst libnotify copyq scrot i3lock feh noto-nerd-fonts noto-fonts"
extra="firefox ranger cmus htop mpv zathura gnome-themes-extra papirus-icon-theme xbattmon"

doas pkg_add $base
if [ "$1" = "-a" ]; then
	doas pkg_add $extra
fi
