#!/bin/sh
# install.sh - instala o desktop IceWM (tema luna-calm) completo no OpenBSD
#
#   sh install.sh       instala o que faltar e aplica tudo
#   sh install.sh -n    so mostra o que faria (nada muda)
#
# Escopo: pacotes (doas pkg_add) e arquivos do seu $HOME.
# Nao mexe em /etc, doas.conf, servicos, rede nem firmware: isso e seu.

set -u

SIMULA=0
case "${1:-}" in
"") ;;
-n) SIMULA=1 ;;
*) printf 'uso: sh install.sh [-n]\n' >&2; exit 2 ;;
esac

# -P: caminho fisico, o mesmo que o readlink -f devolve mais abaixo
REPO=$(cd "$(dirname "$0")" && pwd -P)
BACKUP="$HOME/.icewm-backup-$(date +%Y%m%d-%H%M%S)"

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
#    icewm e pcmanfm-qt (2.5.0, Qt6) vem do pkg_add; xterm, xsetroot, xprop, xbacklight e sndioctl ja vem na base
# ---------------------------------------------------------------------------
P_SESSAO="icewm stow git dbus dunst libnotify copyq xclip feh xdg-utils xdg-user-dirs"
# os do startup de exemplo do IceWM (icewm-startup(5)) e utilitarios da sessao
P_ICEWM="pcmanfm-qt flameshot picom redshift gsimplecal xarchiver viewnior galculator qt6ct lxappearance"
P_FONTES="go-fonts noto-fonts noto-cjk noto-emoji"
P_TEMA="gnome-themes-extra papirus-icon-theme"
P_APPS="firefox ranger cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim--no_x11 fastfetch curl lsblk"

FALHOU=""

# padrao do pkg_info -e para um nome do pkg_add: "nome" vira "nome-*" e
# "nome--flavor" vira "nome-*-flavor" (ex.: vim--no_x11 -> vim-*-no_x11)
padrao() {
	case "$1" in
	*--?*)	echo "${1%%--*}-*-${1#*--}" ;;
	*)	echo "$1-*" ;;
	esac
}

pacotes() {
	falta=""
	for p in $P_SESSAO $P_ICEWM $P_FONTES $P_TEMA $P_APPS $P_EXTRAS; do
		pkg_info -e "$(padrao "$p")" >/dev/null 2>&1 || falta="$falta $p"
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
		pkg_info -e "$(padrao "$p")" >/dev/null 2>&1 || FALHOU="$FALHOU $p"
	done
}

# ---------------------------------------------------------------------------
# 3. dotfiles: cada pasta do repo e um pacote do stow
#    --no-folding: so arquivos viram link; as pastas ficam reais no $HOME,
#    entao o que os programas gravam (historico, cache) nao cai dentro do repo
# ---------------------------------------------------------------------------
DOTS="icewm x11 dunst copyq gtk tmux cmus mpv zathura"
MOVIDOS=0
LISTA=""	# arquivos movidos para o backup, para desfazer se o stow falhar

dotfiles() {
	command -v stow >/dev/null || {
		[ "$SIMULA" -eq 1 ] && { msg "dotfiles: o stow sera instalado antes"; return; }
		aviso "falta o stow: os dotfiles nao foram aplicados"; FALHOU="$FALHOU (dotfiles)"; return
	}
	# arquivo seu no lugar de um link vai para o backup; nada e apagado
	for d in $DOTS; do
		for f in $(cd "$REPO/$d" && find . -type f | sed 's|^\./||'); do
			alvo="$HOME/$f"
			# ja e link para o repo (inclusive por pasta, de uma versao antiga): nao mexe
			[ "$(readlink -f "$alvo" 2>/dev/null)" = "$REPO/$d/$f" ] && continue
			if [ -e "$alvo" ] || [ -L "$alvo" ]; then
				msg "backup: ~/$f"
				faz mkdir -p "$BACKUP/$(dirname "$f")"
				faz mv "$alvo" "$BACKUP/$f"
				MOVIDOS=$((MOVIDOS + 1))
				LISTA="$LISTA $f"
			fi
		done
	done
	msg "dotfiles: $DOTS"
	# shellcheck disable=SC2086 # $DOTS e a lista de pacotes do stow
	if [ "$SIMULA" -eq 1 ]; then
		# com backup pendente o stow -n acusaria conflito no que seria movido
		if [ "$MOVIDOS" -eq 0 ]; then
			stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS
		else
			printf '    [simulacao] stow --no-folding %s (depois do backup)\n' "$DOTS"
		fi
	elif stow -n --no-folding -d "$REPO" -t "$HOME" $DOTS; then
		stow --no-folding -d "$REPO" -t "$HOME" $DOTS || { aviso "o stow falhou"; FALHOU="$FALHOU (dotfiles)"; }
	else
		# conflito: o stow nao aplicaria nada, entao devolve os arquivos ao lugar
		aviso "o stow acusou conflito: nada foi aplicado, devolvendo seus arquivos"
		for f in $LISTA; do
			mv "$BACKUP/$f" "$HOME/$f"
		done
		find "$BACKUP" -type d -empty -delete 2>/dev/null
		MOVIDOS=0
		FALHOU="$FALHOU (dotfiles)"
	fi
}

# ---------------------------------------------------------------------------
# 4. pastas de usuario (Documentos, Downloads, Imagens...) no idioma do $LANG
#    o xdg-user-dirs-update cria as que faltam e grava ~/.config/user-dirs.dirs;
#    pasta que ja existe nao e mexida
# ---------------------------------------------------------------------------
pastas() {
	if ! command -v xdg-user-dirs-update >/dev/null; then
		[ "$SIMULA" -eq 1 ] && { msg "pastas: o xdg-user-dirs sera instalado antes"; return; }
		aviso "falta o xdg-user-dirs: as pastas de usuario nao foram criadas"
		FALHOU="$FALHOU (pastas)"
		return
	fi
	msg "pastas de usuario: xdg-user-dirs-update"
	faz xdg-user-dirs-update || { aviso "o xdg-user-dirs-update falhou"; FALHOU="$FALHOU (pastas)"; }
}

# ---------------------------------------------------------------------------
# resumo
# ---------------------------------------------------------------------------
resumo() {
	if [ "$MOVIDOS" -gt 0 ] && [ "$SIMULA" -eq 0 ]; then
		msg "seus arquivos antigos estao em $BACKUP"
	fi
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
dotfiles
pastas
resumo
