# cwm-config — branch `i3`

Protótipo de desktop do OpenBSD com o **i3**. A base é a configuração padrão do i3 e do i3status
exatamente como o OpenBSD instala (com os patches dos ports `x11/i3` e `x11/i3status`). Por cima
dela entram só a paleta Tango calm do cwm-config (fundo `#262626`, destaque `#729fcf`), a fonte
Go Mono e o que o OpenBSD precisa de diferente. O cwm continua na branch `main`.

Pacotes conferidos nos ports: `i3-4.25.1`, `i3status-2.15`, `dmenu-5.4`.

## Instalar

```sh
git clone -b i3 https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # simulação
sh install.sh       # instala e aplica com stow
```

O `~/.xinitrc` sobe o D-Bus, as cores do `~/.Xresources`, o fundo (feh), o bloqueio automático
(xidle + i3lock depois de 5 minutos parado) e termina em `exec i3`.
dunst e CopyQ sobem pelo `exec` no fim do `~/.config/i3/config`.

## O que muda em relação ao padrão do i3

| Arquivo | Mudança | Por quê |
|---|---|---|
| `~/.config/i3/config` | `font pango:Go Mono 10` | Mesma fonte do cwm-config |
| | `dex` comentado | Não tem port no OpenBSD |
| | Teclas de volume com `sndioctl` | O padrão usa `pactl` (PulseAudio); no OpenBSD é o sndio da base |
| | `dmenu_run` com as cores calm | |
| | Cores das janelas e da barra (`client.*`, `bar { colors }`) | Paleta Tango calm |
| | `exec i3-config-wizard` removido | A config já existe |
| | `position top` na `bar` | Barra em cima, como a do dwm (o padrão do i3 é embaixo) |
| | `gaps inner 6` | Um espaço entre as janelas, como o `gap 6` do cwm |
| | `Print` / `Super+Print` | Print da tela inteira / de uma área (scrot), salvo em `~/Downloads`, como no cwm |
| | `Super+v` CopyQ, `Super+Shift+x` bloqueia (i3lock) | Mesmos atalhos do cwm; dividir na vertical foi para `Super+Shift+v` |
| | `default_border pixel 2` | Janelas sem barra de título, só a borda (as abas continuam nos layouts empilhado e em abas) |
| `~/.config/i3status/config` | Minimalista: espaço livre da `/home`, carga, temperatura, bateria (`apm`), volume e `dd/mm HH:MM`, sem rede | Barra só com o essencial do sistema |

Atalhos: os do padrão do i3, mas com `Super` (`set $mod Mod4`) no lugar do `Alt`, como no cwm.
Os principais são `Super+Enter` terminal, `Super+d` dmenu, `Super+Shift+q` fecha, `Super+1..0`
áreas, `Super+Shift+1..0` leva a janela, `Super+h`/`Super+Shift+v` divide, `Super+s`/`w`/`e` empilhado,
abas, dividido, `Super+Shift+space` flutuante, `Super`+arrastar move a janela flutuante,
`Super+r` redimensiona, `Super+Shift+r` reinicia e `Super+Shift+e` sai. Referência completa:
<https://i3wm.org/docs/userguide.html>.

## Outros pacotes do repo

`x11`, `dunst`, `copyq`, `gtk`, `tmux`, `cmus`, `mpv` e `zathura` são os mesmos da `main`.
Aplicar à mão: `stow --no-folding i3 x11` (e os outros); desfazer com `stow -D i3`.
