# cwm-config

> **Branch `icewm`:** o mesmo setup da `main`, trocando o cwm pelo **IceWM** com o tema
> **luna-calm** (visual do Windows XP redesenhado nas cores Tango do cwm-config: títulos em
> degradê azul `#729fcf`→`#3465a4`, botão de fechar vermelho Tango; barra de tarefas plana e
> escura no estilo do dwm, com o Puffy do Papirus no menu Iniciar). O terminal é o xterm da base, com as cores do `~/.Xresources`.
> Pacote conferido no OpenBSD 8.0: `icewm-4.1.0`. As imagens do
> tema saem de `tools/gerar-pixmaps.py` (Pillow + ImageMagick); mude uma cor e gere de novo.
> Testado no IceWM 3.4.5 (Xvfb); confira no puff com `icewm-preferences(5)`.
>
> Atalhos no estilo do KDE Plasma (`~/.icewm/preferences` e `~/.icewm/keys`): `Super` sozinho ou
> `Alt+F1` menu Iniciar, `Alt+F2` executar, `Alt+Tab` troca de janela, `Alt+F4` fecha, `Alt+F3`
> menu da janela, `Super+PgUp`/`Super+PgDn` maximiza/minimiza, `Super+setas` encaixa a janela,
> `Super+F1..F4` áreas, `Super+Ctrl+←/→` área anterior/próxima (com `Shift` leva a janela),
> `Ctrl+F12` mostra a área de trabalho, `Super+w` lista de janelas, `Ctrl+Alt+t` xterm,
> `Super+e` PCManFM-Qt, `Super+v` CopyQ, `Print` screenshot.
> Gerenciador de arquivos: **PCManFM-Qt** (no OpenBSD só existe a versão Qt, `pcmanfm-qt`), também
> na barra ao lado do xterm. O menu "Programas" é gerado pelo `icewm-menu-fdo` a partir dos `.desktop` instalados.
> Clone: `git clone -b icewm https://github.com/snake-outerheaven/cwm-config ~/cwm-config`.


Desktop do OpenBSD com o **cwm flutuante**, na paleta **calm**: cinza (`#d4d4d4` sobre `#262626`) com destaque
azul Tango (Sky Blue 1, `#729fcf`): borda ativa azul de 1 px, borda de grupo vermelha. Terminal com as 16 cores ANSI do Tango. Sem barra, sem compositor.

**Regra:** tudo fica no `$HOME`, aplicado com `stow`. Nada é instalado fora do `$HOME`
além dos pacotes (`doas pkg_add`); `/etc`, `doas.conf`, serviços e rede ficam com você.

## Instalar

O `install.sh` é o único instalador: instala os pacotes que faltam e aplica os dotfiles.

```sh
git clone https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # simulação: mostra o que faria, nada muda
sh install.sh       # instala e aplica (qualquer outro argumento só mostra o uso)
```

| Grupo | Pacotes |
|---|---|
| Sessão | `stow git dbus dunst libnotify copyq xclip scrot feh xdg-utils xdg-user-dirs` |
| Fontes | `go-fonts` (Go Mono, com serifa), `noto-fonts noto-cjk noto-emoji` (acentos, asiático e emoji no Firefox) |
| Tema | `gnome-themes-extra papirus-icon-theme` |
| Apps | `firefox ranger cmus htop mpv zathura zathura-pdf-mupdf` |
| Extras | `vim--no_x11 fastfetch curl lsblk` (vim sem X: copiar para fora pelo xclip ou copyq) |

`xterm`, `xsetroot`, `xprop`, `xbacklight` e `sndioctl` já vêm na base.
Arquivo seu que estiver no lugar de um link vai para `~/.cwm-backup-DATA`; nada é apagado.
No fim, o `xdg-user-dirs-update` cria as pastas de usuário (Documentos, Downloads, Imagens...) no idioma do `$LANG`.

## Aplicar à mão (sem o instalador)

```sh
cd ~/cwm-config               # o stow usa o pai desta pasta (~) como destino
stow -n -v --no-folding cwm   # mostra o que faria
stow --no-folding cwm         # aplica; repita para cada pacote que quiser
```

| Pacote | Vai para | Para quê |
|---|---|---|
| `cwm` | `~/.cwmrc` | Gerenciador de janelas: aparência, grupos, menus e **todos os atalhos** |
| `x11` | `~/.xinitrc`, `~/.xsession`, `~/.Xresources` | O que sobe com a sessão (D-Bus, fundo, dunst, copyq) e as cores do xterm |
| `dunst` | `~/.config/dunst/dunstrc` | Notificações |
| `copyq` | `~/.config/copyq/calm.ini` | Tema; aplicar uma vez com `copyq loadTheme ~/.config/copyq/calm.ini` |
| `gtk` | `~/.gtkrc-2.0`, `~/.config/gtk-3.0/settings.ini` | Apps GTK no Adwaita escuro com ícones Papirus |
| `tmux`, `cmus`, `mpv`, `zathura` | Cada um no seu lugar em `~/` ou `~/.config/` | Apps do terminal; o `install.sh` aplica todos, à mão são opcionais |

À mão, se um arquivo seu já existir no lugar, o `stow` avisa e não mexe nele: mova o seu primeiro.
Desfazer um pacote: `stow -D cwm`.

Depois de editar o `~/.cwmrc`: `cwm -n -c ~/.cwmrc` testa, `Super+Shift+r` recarrega.

**Wallpaper:** escolha uma vez com `feh --bg-fill caminho/da/imagem`. O feh grava o `~/.fehbg`
(fora do repo) e o `.xinitrc` roda esse arquivo a cada `startx`. Sem `~/.fehbg`, ele usa
`~/.wallpaper.png` se existir; sem nada, o fundo é cinza liso pelo `xsetroot`, que é da base.
Não use ferramentas gráficas de tema (lxappearance): elas gravam por cima dos links do stow, dentro do repo.

**Grupos automáticos:** o CopyQ fica em todos os grupos, o Firefox abre sempre no grupo 3
e o cmus (`xterm -name cmus`, pelo menu) no grupo 4. Janela que "sumiu" provavelmente está lá.

**Bateria:** `Super+i` mostra a carga. Para suspender sozinho com bateria baixa, é preciso mexer no `/etc`, então
fica fora do repo e é opcional: `doas rcctl enable apmd && doas rcctl set apmd flags -A -z 10 && doas rcctl restart apmd`.

## Atalhos (Super = tecla Windows)

| Atalho | Ação |
|---|---|
| `Super+Enter` | Terminal |
| `Super+d` | Lançador do cwm (`menu-exec`): busca em todo o `$PATH` |
| `Super+Tab` | Trocar de janela (menu do cwm) |
| `Alt+Tab` / `Alt+Shift+Tab` | Alternar janelas do grupo |
| `Super+/` | Menu de programas |
| `Super+w` / `Super+Shift+w` | Buscar janela / janelas escondidas |
| `Super+s` | SSH para um host do `known_hosts` |
| `Super+v` | Histórico do CopyQ |
| `Super+i` | Hora, data, volume e bateria numa notificação |
| `Super+g` | Mostra o grupo atual numa notificação |
| `Super+h/j/k/l` | Encaixar na borda |
| `Super+Shift+h/j/k/l` | Mover (60 px por toque) |
| `Super+Ctrl+h/j/k/l` | Redimensionar (60 px por toque) |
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
