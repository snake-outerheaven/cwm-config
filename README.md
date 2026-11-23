# cwm-config

Desktop do OpenBSD com o **cwm flutuante**, Tango com destaque amarelo (`#edd400` sobre `#2e3436`).
Sem barra, sem compositor, sem scripts.

**Regra:** só o ambiente gráfico. O script instala o kit e liga os dotfiles no `$HOME`;
não mexe em `/etc`, `doas.conf`, serviços, rede nem firmware. O resto você instala pelo terminal.

## Instalar

```sh
git clone https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n                 # mostra o que faria
sh install.sh                    # instala e aplica tudo
startx                           # pronto
```

O kit (um programa por função), instalado com `doas pkg_add` só se faltar:

| Função | Pacote |
|---|---|
| Lançador | `rofi` |
| Notificação (Super+i) | `dunst`, `libnotify` |
| Clipboard | `copyq` (Super+v), `xclip` (terminal) |
| Bloqueio | `i3lock` (+ `xidle` da base) |
| Captura | `scrot` |
| Fundo | `feh` |
| Fontes | `gohufont` (cwm, xterm), `noto-nerd-fonts` (rofi, dunst) |
| Música, vídeo, PDF | `cmus`, `mpv`, `zathura` + `zathura-pdf-mupdf` (`tmux` já vem na base) |
| Dotfiles | `stow` |

`cwm`, `xterm`, `xidle`, `xsetroot`, `xbacklight` e `sndioctl` já vêm na base.

Arquivos seus que colidirem vão para `~/.cwm-backup-DATA`. O `stow` roda com `--no-folding`:
só arquivos viram link, então os programas não gravam nada dentro do repo.
Desfazer um pacote: `stow -D --no-folding cwm`.

O `Super+i` mostra a bateria só se houver sensor `acpibat` (notebook); no desktop, só hora, data e volume.

| Pacote | Vai para | Para quê |
|---|---|---|
| `cwm` | `~/.cwmrc` | Gerenciador de janelas: aparência, grupos, menus e **todos os atalhos** |
| `x11` | `~/.xinitrc`, `~/.xsession`, `~/.Xresources` | O que sobe com a sessão (D-Bus, dunst, copyq, xidle) e as cores do xterm |
| `fontconfig` | `~/.config/fontconfig/fonts.conf` | Libera a GohuFont (bitmap) para o cwm e o xterm |
| `fundo` | `~/.local/share/fundos/fundo.jpg` | Foto de fundo, aplicada pelo `.xinitrc` com `feh` (ver `CREDITOS-fundo.md`) |
| `dunst` | `~/.config/dunst/dunstrc` | Notificações |
| `rofi` | `~/.config/rofi/config.rasi` | Lançador (`Super+d`) |
| `copyq` | `~/.config/copyq/tango.ini` | Tema, aplicado sozinho a cada login pelo `.xinitrc` |
| `tmux`, `cmus`, `mpv`, `zathura` | Cada um no seu lugar em `~/` ou `~/.config/` | Cores Tango nesses apps |


Depois de editar o `~/.cwmrc`: `cwm -n -c ~/.cwmrc` testa, `Super+Shift+r` recarrega.

## Atalhos (Super = tecla Windows)

| Atalho | Ação |
|---|---|
| `Super+Enter` | Terminal |
| `Super+d` / `Super+Shift+d` | Lançador de apps / executar comando (`rofi`) |
| `Super+Tab` | Trocar de janela (`rofi`) |
| `Alt+Tab` / `Alt+Shift+Tab` | Alternar janelas do grupo |
| `Super+/` | Menu de programas |
| `Super+w` / `Super+Shift+w` | Buscar janela / janelas escondidas |
| `Super+v` | Histórico do CopyQ |
| `Super+i` | Hora, data, volume e bateria numa notificação |
| `Super+h/j/k/l` | Encaixar na borda |
| `Super+Shift+h/j/k/l` | Mover |
| `Super+Ctrl+h/j/k/l` | Redimensionar |
| `Super+c` / `Super+m` / `Super+Shift+m` / `Super+f` | Centralizar / maximizar / maximizar na vertical / tela cheia |
| `Super+-` / `Super+p` / `Super+n` | Esconder / fixar em todos os grupos / dar nome |
| `Super+Shift+q` | Fechar janela |
| `Super+1..9` / `Super+Shift+1..9` | Ir para o grupo / mandar janela |
| ``Super+` `` / `Super+←/→` | Grupo anterior / percorrer grupos |
| `Print` / `Super+Print` | Print da tela / de uma área (`scrot`, em `~/Downloads`) |
| Teclas de volume e brilho | `sndioctl` / `xbacklight` |
| `Super+Shift+x` / `Super+Shift+r` / `Super+Shift+e` | Bloquear / recarregar o cwm / sair |

| Mouse | Ação |
|---|---|
| `Super` + esquerdo / direito / meio | Mover / redimensionar / mandar para trás |
| No fundo: esquerdo / meio / direito | Menu de janelas / programas / grupos |
