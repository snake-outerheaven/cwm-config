#!/bin/sh
# install.sh - instala o kit do cwm-config no OpenBSD e aplica os dotfiles com stow
#
# O que faz:
#   1. instala com doas pkg_add os pacotes do kit que faltarem
#   2. move para ~/.cwm-backup-DATA os arquivos seus que colidiriam
#   3. aplica os pacotes de dotfiles com stow (links para dentro do repo)
#
# O que NAO faz: nao mexe em /etc, doas.conf, servicos, rede nem firmware;
# nao baixa foto de fundo; nao instala nada fora do kit abaixo.
#
# Uso:  sh install.sh           aplica
#       sh install.sh -n        so mostra o que faria
#
# Depois: startx (ou login pelo xenodm). Nada mais a fazer.

set -eu

# kit grafico: um programa por funcao
#   lancador rofi | notificacao dunst+libnotify | clipboard copyq+xclip
#   bloqueio i3lock | captura scrot | fundo feh | fontes gohu+noto | dotfiles stow
#   musica cmus | video mpv | PDF zathura (tmux ja vem na base)
KIT="stow rofi dunst libnotify copyq xclip i3lock scrot feh gohufont noto-nerd-fonts
cmus mpv zathura zathura-pdf-mupdf"

# pacotes de dotfiles aplicados sempre; fundo entra se a foto estiver no repo
DOTS="cwm x11 fontconfig dunst rofi copyq tmux cmus mpv zathura"

SIMULA=0
[ "${1:-}" = -n ] && SIMULA=1

REPO=$(cd "$(dirname "$0")" && pwd)
BACKUP="$HOME/.cwm-backup-$(date +%Y%m%d-%H%M%S)"

msg() { printf '%s\n' "==> $*"; }
faz() {
	if [ "$SIMULA" -eq 1 ]; then
		printf '    [simulacao] %s\n' "$*"
	else
		"$@"
	fi
}

# 1. checagens
[ "$(uname -s)" = OpenBSD ] || { echo "so OpenBSD" >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "rode como seu usuario, nao como root" >&2; exit 1; }
command -v doas >/dev/null || { echo "falta doas (configure /etc/doas.conf)" >&2; exit 1; }

# 2. pacotes que faltam
FALTA=
for p in $KIT; do
	pkg_info -e "$p-*" >/dev/null 2>&1 || FALTA="$FALTA $p"
done
if [ -n "$FALTA" ]; then
	msg "instalando:$FALTA"
	faz doas pkg_add $FALTA
else
	msg "kit ja instalado"
fi

# 3. dotfiles
[ -f "$REPO/fundo/.local/share/fundos/fundo.jpg" ] && DOTS="$DOTS fundo"

# arquivo de verdade no lugar de um link do stow vai para o backup
for d in $DOTS; do
	( cd "$REPO/$d" && find . -type f ) | while read -r f; do
		alvo="$HOME/${f#./}"
		# ja aponta para o repo (link do stow, ate por pasta): nao e seu, nao mexe
		[ "$(readlink -f "$alvo" 2>/dev/null)" = "$REPO/$d/${f#./}" ] && continue
		if [ -e "$alvo" ] || [ -L "$alvo" ]; then
			msg "backup: $alvo"
			faz mkdir -p "$BACKUP/$(dirname "${f#./}")"
			faz mv "$alvo" "$BACKUP/${f#./}"
		fi
	done
done

# --no-folding: so arquivos viram link; as pastas ficam reais no seu $HOME,
# assim os programas nao gravam arquivos deles dentro do repo
msg "stow: $DOTS"
faz stow --no-folding -d "$REPO" -t "$HOME" $DOTS
[ "$SIMULA" -eq 1 ] || fc-cache -f >/dev/null 2>&1 || true

msg "pronto"
if [ -d "$BACKUP" ]; then msg "seus arquivos antigos: $BACKUP"; fi
msg "agora: startx (ou login pelo xenodm)"
