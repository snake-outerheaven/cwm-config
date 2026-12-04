# cwm-config, branch netbsd (ctwm)

> Branch provisória: o setup do OpenBSD continua na `main`.


Desktop do NetBSD com o **ctwm** da base, na paleta **calm**: cinza (`#d4d4d4` sobre `#262626`) com destaque
azul Tango (Sky Blue 1, `#729fcf`), no jeito do cwm: **sem barra de título**, borda ativa azul de 1 px, tudo pelo
teclado e menus no fundo. As áreas de trabalho I a IX ficam num painel do ctwm que só aparece no `Super+w`. Terminal com as 16 cores ANSI do Tango. Sem barra,
sem compositor.

É o porte do [cwm-config](https://github.com/snake-outerheaven/cwm-config) (OpenBSD) para o NetBSD: mesma
paleta, mesmos atalhos sempre que o ctwm permite, mesmos apps.

**Regra:** tudo fica no `$HOME`, aplicado com `stow`. Nada é instalado fora do `$HOME` além dos pacotes
(`pkgin`); `/etc`, `rc.conf`, `doas.conf`, serviços e rede ficam com você.

## Antes de instalar

O NetBSD não traz `doas` nem `sudo` na base. Como root, uma vez:

```sh
pkgin install doas
echo "permit :wheel" > /usr/pkg/etc/doas.conf   # /usr/pkg/etc = PKG_SYSCONFDIR do pkgsrc; sintaxe em doas.conf(5)
```

Seu usuário precisa estar no grupo `wheel`.

## Instalar

```sh
git clone -b netbsd https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # simulação: mostra o que faria, nada muda
sh install.sh       # instala e aplica
```

| Grupo | Pacotes (pkgsrc) |
|---|---|
| Sessão | `stow git dbus dunst libnotify copyq xclip i3lock xidle scrot feh xbacklight xdg-utils xdg-user-dirs` |
| Fontes | `go-ttf` (Go Mono), `dejavu-ttf` (DejaVu Serif, a fonte com serifa dos apps GTK), `noto-fonts noto-emoji-ttf noto-cjk-fonts` (acentos, emoji e asiático no Firefox) |
| Tema | `gnome-themes-standard papirus-icon-theme` (o GTK3 fica escuro; o GTK2 fica no Adwaita claro, porque o pkgsrc não tem o Adwaita-dark dele) |
| Apps | `firefox lf cmus htop mpv zathura zathura-pdf-mupdf` |
| Extras | `vim fastfetch curl` |

`ctwm`, `xterm`, `xsetroot`, `xprop`, `mixerctl` e a fonte `spleen` dos títulos já vêm na base.
O `ranger` não existe no pkgsrc; o `lf` faz o mesmo papel.
Arquivo seu que estiver no lugar de um link vai para `~/.ctwm-backup-DATA`; nada é apagado.

## Diferenças para o cwm-config

| No OpenBSD (cwm-config) | No NetBSD (ctwm-config) |
|---|---|
| `doas pkg_add` | `doas pkgin install` |
| cwm, grupos 1 a 9 | ctwm, áreas I a IX; o painel aparece no `Super+w` e o `Super+g` diz a área atual |
| `Super+Shift+1..9` manda a janela para o grupo | `Super+o` escolhe as áreas da janela; `Super+Shift+←/→` leva para a área vizinha |
| `Super+d`: lançador do cwm | `Super+d`: menu de programas (o ctwm não tem lançador) |
| `sndioctl` | `mixerctl -w outputs.master+=8` (o nome do controle depende da placa: confira com `mixerctl -a`) |
| `/usr/local/bin/i3lock` | `/usr/pkg/bin/i3lock` |
| xenodm | xdm (`xdm=YES` no `/etc/rc.conf`) ou `startx` |
| ranger | lf |

## Atalhos

| Tecla | Faz |
|---|---|
| `Super+Return` | xterm |
| `Super+d` / botão do meio no fundo | Menu de programas |
| `Super+/` / clique esquerdo no fundo | Lista de janelas (inclusive as escondidas) |
| `Super+Tab`, `Alt+Tab` | Próxima janela da área |
| `Super+1..9`, `Super+←/→` | Troca de área |
| `Super+Shift+←/→` | Leva a janela para a área vizinha |
| `Super+o` / `Super+p` | Escolhe as áreas da janela / fixa em todas |
| `Super+h/j/k/l` | Move a janela |
| `Super+Shift+h/j/k/l` | Redimensiona |
| `Super+Ctrl+h/l/k/j` | Metade esquerda, direita, de cima, de baixo |
| `Super+m` / `Super+f` | Maximiza / tela cheia |
| `Super+espaço` / direito na borda | Menu da janela (no lugar da barra de título) |
| `Super+w` / `Super+g` | Mostra ou esconde o painel das áreas / diz a área atual |
| `Super+-` | Esconde (volta pelo `Super+/`) |
| `Super+Shift+q` | Fecha |
| `Super+v` | CopyQ |
| `Super+i` | Hora, data e bateria numa notificação (bateria pelo `envstat -d acpibat0`) |
| `Super+Shift+x` | Bloqueia a tela (i3lock) |
| `Super+Shift+r` / `Super+Shift+e` | Recarrega o ctwm / sai |
| `Print` / `Super+Print` | Print da tela / de uma área, salvo em Downloads |
| Mouse: `Super`+esquerdo / direito / meio | Move / redimensiona / manda para trás |

Depois de editar o `~/.ctwmrc`: `ctwm --cfgchk` confere, `Super+Shift+r` recarrega.

## Aplicar à mão (sem o instalador)

```sh
cd ~/cwm-config
stow -n -v --no-folding ctwm   # mostra o que faria
stow --no-folding ctwm         # aplica; repita para x11, dunst, copyq, gtk, tmux, cmus, mpv, zathura
```

**Wallpaper:** `feh --bg-fill caminho/da/imagem` grava o `~/.fehbg`, e o `.xinitrc` roda esse arquivo a cada
`startx`. Sem ele, o fundo é cinza liso.

**Serviços que ficam com você:** para o D-Bus do sistema, `dbus=YES` no `/etc/rc.conf`; para login gráfico,
`xdm=YES`. O `.xinitrc` já sobe o D-Bus da sessão sozinho.
