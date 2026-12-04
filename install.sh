#!/bin/sh
# install.sh - instala o desktop ctwm completo no NetBSD (porte do cwm-config)
#
#   sh install.sh       instala o que faltar e aplica tudo
#   sh install.sh -n    so mostra o que faria (nada muda)
#
# Escopo: pacotes (pkgin, via doas ou sudo) e arquivos do seu $HOME.
# Nao mexe em /etc, rc.conf, doas.conf, servicos, rede nem firmware: isso e seu.

set -u

SIMULA=0
case "${1:-}" in
"") ;;
-n) SIMULA=1 ;;
*) printf 'uso: sh install.sh [-n]\n' >&2; exit 2 ;;
esac

# -P: caminho fisico, o mesmo que o readlink -f devolve mais abaixo
REPO=$(cd "$(dirname "$0")" && pwd -P)
BACKUP="$HOME/.ctwm-backup-$(date +%Y%m%d-%H%M%S)"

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
	[ "$(uname -s)" = NetBSD ] || { aviso "este instalador e so para NetBSD"; exit 1; }
	[ "$(id -u)" -ne 0 ] || { aviso "rode como o seu usuario, nao como root"; exit 1; }
	# o NetBSD nao traz doas nem sudo na base: um dos dois vem do pkgsrc
	if command -v doas >/dev/null; then
		ROOT=doas
	elif command -v sudo >/dev/null; then
		ROOT=sudo
	else
		aviso "falta doas ou sudo: como root, rode 'pkgin install doas' e configure o /usr/pkg/etc/doas.conf"
		exit 1
	fi
	command -v pkgin >/dev/null || { aviso "falta o pkgin: habilite no sysinst ou siga a pagina do pkgsrc"; exit 1; }
}

# ---------------------------------------------------------------------------
# 2. pacotes: um programa por funcao (nomes conferidos no pkgsrc)
#    ctwm, xterm, xsetroot, xprop e mixerctl ja vem na base do NetBSD;
#    a fonte dos titulos (spleen) tambem
#    o ranger nao existe no pkgsrc: o lf faz o mesmo papel
# ---------------------------------------------------------------------------
P_SESSAO="stow git dbus dunst libnotify copyq xclip i3lock xidle scrot feh xbacklight xdg-utils xdg-user-dirs"
P_FONTES="go-ttf dejavu-ttf noto-fonts noto-emoji-ttf noto-cjk-fonts"
P_TEMA="gnome-themes-standard papirus-icon-theme"
P_APPS="firefox lf cmus htop mpv zathura zathura-pdf-mupdf"
P_EXTRAS="vim fastfetch curl"

FALHOU=""
ROOT=""

# padrao do pkg_info -e: "nome" vira "nome-[0-9]*" (qualquer versao)
padrao() {
	echo "$1-[0-9]*"
}

pacotes() {
	falta=""
	for p in $P_SESSAO $P_FONTES $P_TEMA $P_APPS $P_EXTRAS; do
		pkg_info -e "$(padrao "$p")" >/dev/null 2>&1 || falta="$falta $p"
	done
	if [ -z "$falta" ]; then
		msg "pacotes: tudo instalado"
		return
	fi
	msg "pacotes a instalar:$falta"
	# nao confiamos no codigo de saida do pkgin: conferimos depois, um a um,
	# quem ficou de fora
	# shellcheck disable=SC2086 # $falta precisa virar varios argumentos
	faz "$ROOT" pkgin -y install $falta || true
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
DOTS="ctwm x11 dunst copyq gtk tmux cmus mpv zathura"
MOVIDOS=0
LISTA=""	# arquivos movidos para o backup, para desfazer se o stow falhar

dotfiles() {
	command -v stow >/dev/null || {
		[ "$SIMULA" -eq 1 ] && { msg "dotfiles: o stow sera instalado antes"; return; }
		aviso "falta o stow: os dotfiles nao foram aplicados"; FALHOU="$FALHOU (dotfiles)"; return
	}
	# arquivo seu no lugar de um link vai para o backup; nada e apagado
	for d in $DOTS; do
		# set -f: um nome com * ? [ nao vira glob (os nomes do repo nao tem espaco)
		set -f
		for f in $(cd "$REPO/$d" && find . -type f | sed 's|^\./||'); do
			alvo="$HOME/$f"
			# ja e link para o repo (inclusive por pasta, de uma versao antiga): nao mexe
			[ "$(readlink -f "$alvo" 2>/dev/null)" = "$REPO/$d/$f" ] && continue
			if [ -e "$alvo" ] || [ -L "$alvo" ]; then
				msg "backup: ~/$f"
				faz mkdir -p "$BACKUP/$(dirname "$f")" &&
				faz mv "$alvo" "$BACKUP/$f" || {
					aviso "nao consegui mover ~/$f para o backup"
					FALHOU="$FALHOU (backup)"
					continue
				}
				MOVIDOS=$((MOVIDOS + 1))
				LISTA="$LISTA $f"
			fi
		done
		set +f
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
		volta=0
		set -f
		for f in $LISTA; do
			if mv "$BACKUP/$f" "$HOME/$f"; then
				volta=$((volta + 1))
			else
				aviso "nao consegui devolver ~/$f: ele continua em $BACKUP"
			fi
		done
		set +f
		find "$BACKUP" -type d -empty -delete 2>/dev/null
		MOVIDOS=$((MOVIDOS - volta))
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
