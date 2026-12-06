# cwm-config — branch `icewm`

Desktop do OpenBSD com o **IceWM**, configurado do jeito nativo dele, e o tema **luna-calm**:
as janelas no estilo do Windows XP, redesenhadas nas cores Tango da paleta calm (títulos em
degradê azul `#729fcf`→`#3465a4`, botão de fechar vermelho Tango), barra de tarefas plana e
escura no estilo do dwm (`#1c1c1c`, Go Mono, áreas `I II III IV`) e o Puffy do Papirus no
botão do menu Iniciar. O terminal é o xterm da base, com as 16 cores ANSI do Tango.

Pacote conferido no OpenBSD 8.0: `icewm-4.1.0`. Testado no IceWM 3.4.5 (Xvfb); confira as
opções no puff com `icewm-preferences(5)`.

**Regra:** tudo fica no `$HOME`, aplicado com `stow`. Nada é instalado fora do `$HOME` além
dos pacotes (`doas pkg_add`); `/etc`, `doas.conf`, serviços e rede ficam com você.

## Instalar

```sh
git clone -b icewm https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # simulação: mostra o que faria, nada muda
sh install.sh       # instala e aplica (qualquer outro argumento só mostra o uso)
```

| Grupo | Pacotes |
|---|---|
| Sessão | `icewm pcmanfm-qt stow git dbus dunst libnotify copyq xclip scrot feh xdg-utils xdg-user-dirs` |
| Fontes | `go-fonts` (Go Mono), `noto-fonts noto-cjk noto-emoji` (acentos, asiático e emoji no Firefox) |
| Tema | `gnome-themes-extra papirus-icon-theme` |
| Apps | `firefox ranger cmus htop mpv zathura zathura-pdf-mupdf` |
| Extras | `vim--no_x11 fastfetch curl lsblk` |

`xterm`, `xcalc`, `xsetroot`, `xprop`, `xbacklight` e `sndioctl` já vêm na base. O PCManFM-Qt
é a única versão do PCManFM no OpenBSD (`x11/lxqt/pcmanfm-qt`). Arquivo seu que estiver no
lugar de um link vai para `~/.icewm-backup-DATA`; nada é apagado. No fim, o
`xdg-user-dirs-update` cria as pastas de usuário no idioma do `$LANG`.

## Sessão nativa

O `~/.xinitrc` (lido também pelo `~/.xsession` do xenodm) só sobe o D-Bus, carrega as cores do
`~/.Xresources` e termina em `exec icewm-session`. O `icewm-session` cuida do resto:

| Peça | O que faz |
|---|---|
| `icewm` | O gerenciador de janelas |
| `icewmbg` | O fundo: `~/.wallpaper.png` redimensionado para a tela; sem a imagem, cinza `#262626` |
| `~/.icewm/startup` | dunst, CopyQ na bandeja e o cache do menu "Programas" (`icewm-startup(5)`) |
| `~/.icewm/shutdown` | Encerra o CopyQ e o dunst ao sair (`icewm-shutdown(5)`) |

**Wallpaper:** copie a imagem para `~/.wallpaper.png` (fica fora do repo).

## Arquivos do IceWM (`~/.icewm/`)

| Arquivo | Para quê |
|---|---|
| `preferences` | Comportamento: foco por clique, 4 áreas, relógio `%d/%m %H:%M`, CPU e RAM na barra, fundo |
| `theme` | Aponta para `themes/luna-calm/default.theme` |
| `themes/luna-calm/` | Cores, fontes e os pixmaps XPM das bordas, títulos e botões |
| `keys` | Atalhos de programas (o exemplo do IceWM adaptado ao OpenBSD) |
| `menu` | Menu Iniciar: o submenu "Programas" vem do `icewm-menu-fdo` |
| `toolbar` | Botões da barra: xterm, Firefox, PCManFM-Qt |
| `startup`, `shutdown` | Scripts da sessão (executáveis) |

O menu "Programas" é gerado na hora pelo `icewm-menu-fdo` a partir dos `.desktop` instalados,
então todo programa que você instalar aparece sozinho (o menu se atualiza a cada 60 s).

Os pixmaps do tema saem de `tools/gerar-pixmaps.py` (Pillow + ImageMagick): mude uma cor no
script e gere de novo com `python3 tools/gerar-pixmaps.py icewm/.icewm/themes/luna-calm`. O
botão do Puffy (`taskbar/icewm.xpm`) vem do tema de ícones Papirus (GPL-3.0); veja
`taskbar/CREDITS`.

Depois de editar: `icesh restart` recarrega o IceWM e `icesh keys` recarrega só os atalhos.

## Atalhos

Os atalhos de janela são os **padrões do próprio IceWM**: o `preferences` não sobrescreve
nenhum. A lista completa está em `icewm-preferences(5)` (opções `Key*`).

| Atalho | Ação |
|---|---|
| `Ctrl+Esc` ou a tecla Super sozinha | Menu Iniciar |
| `Alt+Tab` / `Alt+Shift+Tab` | Trocar de janela |
| `Alt+Esc` / `Alt+grave` | Próxima janela / próxima da mesma aplicação |
| `Alt+F4` / `Alt+F9` / `Alt+F10` / `Alt+F11` | Fechar / minimizar / maximizar / tela cheia |
| `Alt+F5` / `Alt+F12` | Restaurar / enrolar na barra de título |
| `Alt+F7` / `Alt+F8` | Mover / redimensionar pelo teclado |
| `Alt+F2` | Fixar a janela em todas as áreas |
| `Alt+Space` / `Shift+Esc` | Menu da janela |
| `Ctrl+Alt+1..4` / `Ctrl+Alt+Shift+1..4` | Ir para a área / levar a janela |
| `Ctrl+Alt+←/→` | Área anterior / próxima |
| `Ctrl+Alt+d` | Mostrar a área de trabalho |
| `Ctrl+Alt+Space` | Barra de executar comando |
| `Ctrl+Alt+Esc` | Lista de janelas |
| `Ctrl+Alt+teclado numérico` | Posicionar a janela em uma das 9 regiões da tela |
| `Ctrl+Alt+Del` | Diálogo de sair / reiniciar |

Programas (`~/.icewm/keys`, o exemplo que vem com o IceWM com comandos do OpenBSD):

| Atalho | Ação |
|---|---|
| `Ctrl+Alt+t` | xterm |
| `Ctrl+Alt+b` / `Ctrl+Alt+s` | Firefox em branco / DuckDuckGo |
| Teclas de volume, `Super+KP_Add` / `Super+KP_Subtract` | Volume com `sndioctl` (5%) |
| Tecla de calculadora | `xcalc` |
| `Super+p` | Menu de monitores (`icewm-menu-xrandr`) |

## Outros pacotes do repo

| Pacote | Vai para | Para quê |
|---|---|---|
| `x11` | `~/.xinitrc`, `~/.xsession`, `~/.Xresources` | Sessão e cores do xterm |
| `dunst` | `~/.config/dunst/dunstrc` | Notificações |
| `copyq` | `~/.config/copyq/calm.ini` | Tema; aplicar uma vez com `copyq loadTheme ~/.config/copyq/calm.ini` |
| `gtk` | `~/.gtkrc-2.0`, `~/.config/gtk-3.0/settings.ini` | Apps GTK no Adwaita escuro com ícones Papirus |
| `tmux`, `cmus`, `mpv`, `zathura` | Cada um no seu lugar em `~/` ou `~/.config/` | Apps do terminal |

Aplicar à mão, sem o instalador:

```sh
cd ~/cwm-config                 # o stow usa o pai desta pasta (~) como destino
stow -n -v --no-folding icewm   # mostra o que faria
stow --no-folding icewm x11     # aplica; repita para os outros pacotes
```

Se um arquivo seu já existir no lugar, o `stow` avisa e não mexe nele: mova o seu primeiro.
Desfazer: `stow -D icewm`. Não use ferramentas gráficas de tema (lxappearance): elas gravam
por cima dos links do stow, dentro do repo.

O cwm, configuração original deste repositório, continua na branch `main`.
