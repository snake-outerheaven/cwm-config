# cwm-config

Desktop do OpenBSD com o **cwm flutuante**, na paleta **calm**: cinza (`#d4d4d4` sobre `#262626`) com destaque
amarelo Tango (`#edd400`): borda ativa amarela de 1 px, borda de grupo vermelha. Sem barra, sem compositor.

**Regra:** tudo fica no `$HOME`, aplicado com `stow`. Nada é instalado fora do `$HOME`
além dos pacotes (`doas pkg_add`); `/etc`, `doas.conf`, serviços e rede ficam com você.

## Instalar

O `install.sh` é o único instalador: instala os pacotes que faltam e aplica os dotfiles.

```sh
git clone https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # simulação: mostra o que faria, nada muda
sh install.sh       # instala e aplica
```

| Grupo | Pacotes |
|---|---|
| Sessão | `stow git dbus dunst libnotify copyq xclip i3lock scrot feh xbattmon xdg-utils` |
| Fonte | `go-fonts` (Go Mono, com serifa) |
| Tema | `gnome-themes-extra papirus-icon-theme` |
| Apps | `firefox ranger cmus htop mpv zathura zathura-pdf-mupdf` |

`cwm`, `xterm`, `xidle`, `xsetroot`, `xprop`, `xbacklight` e `sndioctl` já vêm na base.
Arquivo seu que estiver no lugar de um link vai para `~/.cwm-backup-DATA`; nada é apagado.

## Aplicar à mão (sem o instalador)

```sh
stow -n -v --no-folding cwm   # mostra o que faria
stow --no-folding cwm         # aplica; repita para cada pacote que quiser
```

| Pacote | Vai para | Para quê |
|---|---|---|
| `cwm` | `~/.cwmrc` | Gerenciador de janelas: aparência, grupos, menus e **todos os atalhos** |
| `x11` | `~/.xinitrc`, `~/.xsession`, `~/.Xresources` | O que sobe com a sessão (D-Bus, fundo, dunst, copyq, xbattmon, xidle) e as cores do xterm |
| `dunst` | `~/.config/dunst/dunstrc` | Notificações |
| `copyq` | `~/.config/copyq/calm.ini` | Tema; aplicar uma vez com `copyq loadTheme ~/.config/copyq/calm.ini` |
| `gtk` | `~/.gtkrc-2.0`, `~/.config/gtk-3.0/settings.ini` | Apps GTK no Adwaita escuro com ícones Papirus |
| `tmux`, `cmus`, `mpv`, `zathura` | Cada um no seu lugar em `~/` ou `~/.config/` | Opcionais |

À mão, se um arquivo seu já existir no lugar, o `stow` avisa e não mexe nele: mova o seu primeiro.
Desfazer um pacote: `stow -D cwm`.

Depois de editar o `~/.cwmrc`: `cwm -n -c ~/.cwmrc` testa, `Super+Shift+r` recarrega.

**Wallpaper:** ponha uma imagem em `~/.wallpaper.png` (fora do repo). Sem ela, o fundo é cinza liso.
Não rode `feh --bg-*` à mão nem use ferramentas gráficas de tema: elas reescrevem os arquivos
através do link do stow, dentro do repo.

**Bateria:** no notebook, o `xbattmon` mostra uma faixa na borda da tela (só sobe se o `apm`
informar carga). Para suspender sozinho com bateria baixa, é preciso mexer no `/etc`, então
fica fora do repo e é opcional: `doas rcctl set apmd flags -A -z 10 && doas rcctl restart apmd`.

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
