#!/bin/sh
# install.sh - instala o desktop cwm completo no OpenBSD
#
#   sh install.sh       instala o que faltar e aplica tudo
#   sh install.sh -n    so mostra o que faria (nada muda)
#
# Escopo: pacotes (doas pkg_add) e arquivos do seu $HOME.
# Nao mexe em /etc, doas.conf, servicos, rede nem firmware: isso e seu.

set -u

SIMULA=0
[ "${1:-}" = -n ] && SIMULA=1

msg()  { printf '==> %s\n' "$*"; }
aviso() { printf '!!  %s\n' "$*" >&2; }
faz() {
	if [ "$SIMULA" -eq 1 ]; then
		printf '    [simulacao] %s\n' "$*"
	else
		"$@"
	fi
}

# ---------------------------------------------------------------------------
# 1. checagens
# ---------------------------------------------------------------------------
checagens() {
	[ "$(uname -s)" = OpenBSD ] || { aviso "este instalador e so para OpenBSD"; exit 1; }
	[ "$(id -u)" -ne 0 ] || { aviso "rode como o seu usuario, nao como root"; exit 1; }
	command -v doas >/dev/null || { aviso "falta o doas: configure o /etc/doas.conf"; exit 1; }
}

# ---------------------------------------------------------------------------
# 2. pacotes: um programa por funcao (nomes conferidos no openports.pl)
#    cwm, xterm, xidle, xsetroot, xprop, xbacklight e sndioctl ja vem na base
# ---------------------------------------------------------------------------
P_SESSAO="stow git dbus dmenu dunst libnotify copyq xclip i3lock scrot feh xbattmon xdg-utils"
P_FONTES="noto-fonts noto-nerd-fonts"
P_TEMA="gnome-themes-extra papirus-icon-theme"
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"

FALHOU=""

pacotes() {
	falta=""
	for p in $P_SESSAO $P_FONTES $P_TEMA $P_APPS; do
		pkg_info -e "$p-*" >/dev/null 2>&1 || falta="$falta $p"
	done
	if [ -z "$falta" ]; then
		msg "pacotes: tudo instalado"
		return
	fi
	msg "pacotes a instalar:$falta"
	# pkg_add segue nos outros se um falhar; conferimos depois quem ficou de fora
	# shellcheck disable=SC2086 # $falta precisa virar varios argumentos
	faz doas pkg_add $falta || true
	[ "$SIMULA" -eq 1 ] && return
	for p in $falta; do
		pkg_info -e "$p-*" >/dev/null 2>&1 || FALHOU="$FALHOU $p"
	done
}

# ---------------------------------------------------------------------------
# resumo
# ---------------------------------------------------------------------------
resumo() {
	if [ "$SIMULA" -eq 1 ]; then
		msg "simulacao: nada foi alterado"
	fi
	if [ -n "$FALHOU" ]; then
		aviso "nao instalados:$FALHOU (rode de novo ou instale a mao)"
		exit 1
	fi
	exit 0
}

checagens
pacotes
resumo
