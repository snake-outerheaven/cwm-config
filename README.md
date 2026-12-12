# wm-installer

An OpenBSD desktop with a choice of three window managers on one shared base:

- **cwm**, floating (from base): no bar, no compositor, every key in `~/.cwmrc`.
- **i3**, tiling: the stock OpenBSD i3 config with minimal changes, and a minimal i3status bar at the top.
- **dwm**, tiling, with **st**: both built from `src/` with their patches and installed into `~/.local`.

All three use the **calm** palette: gray (`#d4d4d4` on `#262626`) with a Tango red accent (Scarlet Red 1, `#ef2929`).
The terminal uses the 16 Tango ANSI colors.

**Rule:** everything lives in `$HOME` and is applied with `stow`. Nothing is installed outside `$HOME`
except packages (`doas pkg_add`); `/etc`, `doas.conf`, services and network are yours.

## Install

`install.sh` is the only installer. It installs the missing packages, applies the dotfiles
and records which window manager the session starts.

```sh
git clone https://github.com/snake-outerheaven/wm-installer ~/wm-installer
cd ~/wm-installer
sh install.sh -n cwm    # dry run: shows what it would do, nothing changes
sh install.sh cwm       # install and apply, with cwm
sh install.sh i3        # or with i3
sh install.sh dwm       # or with dwm and st
```

The choice goes to `~/.config/wm-installer/wm`, and the last line of `~/.xinitrc` runs it
(cwm if the file is missing or the chosen WM is not installed). To switch, run the installer
again with the other name and restart X.

| Group | Packages |
|---|---|
| Session | `stow git dbus dunst libnotify copyq xclip i3lock scrot feh xdg-utils xdg-user-dirs` |
| i3 only | `i3 i3status dmenu` |
| dwm only | `dmenu` (dwm and st are built from `src/`) |
| Fonts | `go-fonts` (Go Mono), `noto-fonts noto-cjk noto-emoji` (accents, CJK and emoji in Firefox) |
| Theme | `gnome-themes-extra papirus-icon-theme` |
| Apps | `firefox ranger cmus htop mpv zathura zathura-pdf-mupdf` |
| Extras | `vim fastfetch curl lsblk` |

`cwm`, `xterm`, `xidle`, `xsetroot`, `xprop`, `xbacklight` and `sndioctl` are already in base.
A file of yours where a link should go is moved to `~/.wm-installer-backup-DATE`; nothing is deleted.
At the end, `xdg-user-dirs-update` creates the user folders (Documents, Downloads, Pictures...) in the `$LANG` language.

## Layout

Each folder is a stow package, except `src/`. The base is shared; one folder per window manager sits on top.
`src/` holds the dwm and st sources and their patches: `install.sh dwm` builds them, it never stows them.

| Package | Goes to | What for |
|---|---|---|
| `cwm` | `~/.cwmrc` | cwm: look, groups, menus and **every key** |
| `i3` | `~/.config/i3/config`, `~/.config/i3status/config` | i3 and its bar |
| `dwm` | `~/.local/bin/dwm-status` | The dwm bar (cpu, memory, volume, battery, date) |
| `bin` | `~/.local/bin/wmi-volume`, `wmi-brightness`, `wmi-idle-lock` | Volume, brightness and idle lock for every WM, on OpenBSD and FreeBSD |
| `x11` | `~/.xinitrc`, `~/.xsession`, `~/.Xresources` | The session (D-Bus, wallpaper, dunst, copyq, idle lock, then the WM) and the xterm colors |
| `dunst` | `~/.config/dunst/dunstrc` | Notifications |
| `copyq` | `~/.config/copyq/calm.ini` | Theme; apply once with `copyq loadTheme ~/.config/copyq/calm.ini` |
| `gtk` | `~/.gtkrc-2.0`, `~/.config/gtk-3.0/settings.ini` | GTK apps in dark Adwaita with Papirus icons |
| `tmux`, `cmus`, `mpv`, `zathura` | Each in its place in `~/` or `~/.config/` | Terminal apps |

By hand, without the installer:

```sh
cd ~/wm-installer                  # stow uses the parent of this folder (~) as the target
stow -n -v --no-folding cwm x11    # show what it would do
stow --no-folding cwm x11          # apply; add any other package you want
mkdir -p ~/.config/wm-installer && echo cwm > ~/.config/wm-installer/wm
```

If a file of yours is already in place, `stow` warns and leaves it alone: move yours first.
Undo a package: `stow -D cwm`.

**Wallpaper:** pick one once with `feh --bg-fill path/to/image`. feh writes `~/.fehbg`
(outside the repo) and `.xinitrc` runs it on every `startx`. Without `~/.fehbg` it uses
`~/.wallpaper.png` if present; with neither, the background is plain gray via `xsetroot` (from base).
Don't use graphical theme tools (lxappearance): they write over the stow links, inside the repo.

**Auto lock:** `wmi-idle-lock` (xidle on OpenBSD) runs `i3lock` after 5 idle minutes, in every WM.
To lock before suspending too (lid closed, `zzz`), that needs `/etc`, so it is optional and by hand:

```sh
printf '#!/bin/sh\npkill -USR1 -x xidle\nsleep 1\n' | doas tee /etc/apm/suspend >/dev/null
doas chmod 755 /etc/apm/suspend && doas ln -sf suspend /etc/apm/hibernate
doas rcctl enable apmd && doas rcctl start apmd
```

## cwm

After editing `~/.cwmrc`: `cwm -n -c ~/.cwmrc` tests it, `Super+Shift+r` reloads.

**Auto groups:** CopyQ is in every group, Firefox always opens in group 3
and cmus (`xterm -name cmus`, from the menu) in group 4. A window that "vanished" is probably there.

**Battery:** `Super+i` shows the charge. Suspending on low battery needs `/etc`, so it stays out of
the repo and is optional: `doas rcctl enable apmd && doas rcctl set apmd flags -A -z 10 && doas rcctl restart apmd`.

| Key (Super = Windows key) | Action |
|---|---|
| `Super+Enter` | Terminal |
| `Super+d` | cwm launcher (`menu-exec`): searches the whole `$PATH` |
| `Super+Tab` | Switch window (cwm menu) |
| `Alt+Tab` / `Alt+Shift+Tab` | Cycle the windows of the group |
| `Super+/` | Program menu |
| `Super+w` / `Super+Shift+w` | Find a window / hidden windows |
| `Super+s` | SSH to a host in `known_hosts` |
| `Super+v` | CopyQ history |
| `Super+i` | Time, date, volume and battery in a notification |
| `Super+g` | Current group in a notification |
| `Super+h/j/k/l` | Snap to an edge |
| `Super+Shift+h/j/k/l` | Move (60 px per press) |
| `Super+Ctrl+h/j/k/l` | Resize (60 px per press) |
| `Super+c` / `Super+m` / `Super+Shift+m` / `Super+f` | Center / maximize / maximize vertically / fullscreen |
| `Super+-` / `Super+p` / `Super+n` | Hide / pin to all groups / name it |
| `Super+Shift+q` | Close window |
| `Super+1..9` / `Super+Shift+1..9` | Go to group / send window |
| ``Super+` `` / `Super+←/→` | Previous group / cycle groups |
| `Print` / `Super+Print` | Screenshot of the screen / an area (`scrot`, to `~/Downloads`) |
| Volume and brightness keys | `sndioctl` / `xbacklight` |
| `Super+Shift+x` / `Super+Shift+r` / `Super+Shift+e` | Lock / reload cwm / quit |

| Mouse | Action |
|---|---|
| `Super` + left / right / middle | Move / resize / send to back |
| On the background: left / middle / right | Window / program / group menu |

## i3

The base is the default i3 and i3status config exactly as OpenBSD installs it (with the patches
from the `x11/i3` and `x11/i3status` ports). Checked in the ports tree: `i3-4.25.1`, `i3status-2.15`, `dmenu-5.4`.
`i3 -C -c ~/.config/i3/config` validates the config.

| File | Change from the defaults | Why |
|---|---|---|
| `~/.config/i3/config` | `set $mod Mod4` | Super instead of Alt, as in cwm |
| | `font pango:Go Mono 10` | Same font as cwm |
| | `dex` commented out, `exec i3-config-wizard` removed | No OpenBSD port; the config already exists |
| | Volume keys use `sndioctl` | The default uses `pactl` (PulseAudio); OpenBSD has sndio in base |
| | `dmenu_run`, window and bar colors | Calm Tango palette |
| | `position top` in `bar` | Bar at the top |
| | `default_border pixel 2` | No title bars, just the border |
| | `gaps inner 6` | A small gap between windows, like `gap 6` in cwm |
| | `Super+v` CopyQ, `Super+Shift+x` lock | Same keys as cwm; vertical split moved to `Super+Shift+v` |
| | `Print` / `Super+Print` | Same scrot commands as cwm, to `~/Downloads` |
| `~/.config/i3status/config` | Free space on `/home`, load, temperature, battery (`apm`), volume, `dd/mm HH:MM`; no network | Only the system essentials |

Keys are the i3 defaults with Super. Full reference: <https://i3wm.org/docs/userguide.html>.

## dwm

dwm 6.4 and st 0.9.3 (base [st-flexipatch](https://github.com/bakkeby/st-flexipatch)) live in `src/`,
with the diffs that made them in `src/patches/`. `sh install.sh dwm` builds both with `make` and installs
them into `~/.local` (no doas); `~/.xinitrc` puts `~/.local/bin` first in `$PATH`, so this st wins over
the st package. To change something, edit `src/dwm/config.h` or `src/st/config.h` and run the installer again.

dwm patches: pertag, vanitygaps, attachbottom, swallow, togglefullscreen, systray, cyclelayouts, movestack,
scratchpad, autostart. st patches: scrollback (also with the mouse), reflow, keyboard select (vi mode),
boxdraw, clipboard, anysize, xresources (so st takes its colors from `~/.Xresources`).

Workspaces are I to IX. `dwm-status` writes the bar every 5 seconds; with no battery (a desktop) the battery
block and the low battery warnings disappear. `dwm-status -1` prints the line once to test it.

dwm keeps its own modifier, **Alt** (`Mod1`); Super+Alt changes the gaps.

| Key | Action |
|---|---|
| `Alt+Shift+Enter` | Terminal (st) |
| ``Alt+` `` | Scratchpad: a floating st that shows and hides |
| `Alt+p` | dmenu |
| `Alt+w` / `Alt+e` / `Alt+v` | Firefox / ranger / CopyQ history |
| `Alt+j` / `Alt+k` | Focus next / previous window |
| `Alt+Shift+j` / `Alt+Shift+k` | Move the window down / up the stack |
| `Alt+Enter` | Swap with the master |
| `Alt+h` / `Alt+l` | Shrink / grow the master area |
| `Alt+i` / `Alt+d` | More / fewer windows in the master area |
| `Alt+t` / `Alt+m` / `Alt+f` | Tile / monocle / floating layout |
| `Alt+Ctrl+,` / `Alt+Ctrl+.` | Cycle through the 14 layouts |
| `Alt+Space` / `Alt+Shift+Space` | Previous layout / toggle floating |
| `Alt+y` | Fullscreen |
| `Alt+b` | Show / hide the bar |
| `Alt+1..9` / `Alt+Shift+1..9` | Go to workspace / send window (`Alt+0`: all) |
| `Alt+Tab` | Previous workspace |
| `Alt+Shift+c` | Close window |
| `Print` / `Alt+Print` | Screenshot of the screen / an area (`scrot`, to `~/Downloads`) |
| Volume and brightness keys | `sndioctl` / `xbacklight` |
| `Alt+Shift+x` / `Alt+Shift+q` | Lock / quit dwm |
| `Super+Alt+0` / `Super+Alt+Shift+0` | Toggle gaps / default gaps |
| `Alt` + left / middle / right drag | Move / toggle floating / resize |

## FreeBSD (experimental, branch `freebsd`)

`install.sh` loads `lib/openbsd.sh` or `lib/freebsd.sh` by `uname -s`; on OpenBSD nothing changes.
On FreeBSD 15 it installs with `sudo pkg install`. The package names come from the ports tree
(freshports.org and cgit.freebsd.org, December 2026), not from a running system yet, so check them first:

```sh
sh lib/freebsd-check.sh     # prints MISSING for any name pkg does not know (no root, after pkg update)
sh lib/freebsd-test.sh cwm  # installs and tests everything: names, deps, binaries, dwm/st build, Xvfb
```

| OpenBSD | FreeBSD | Note |
|---|---|---|
| `i3lock` | `i3lock-color` | Also installs `bin/i3lock`; it conflicts with `deskutils/i3lock` |
| `i3status` | `i3status` | Port is now `deskutils/i3status` |
| `ranger` | `py312-ranger` | Name follows the default Python (3.12 since June 2026); origin `sysutils/py-ranger` |
| (FreeBSD only) | `pcmanfm nsxiv libreoffice mixertui` | File manager, image viewer, office suite, sound mixer (TUI); LibreOffice in Portuguese is a separate package |
| `go-fonts` | `gofont-ttf` | |
| `noto-fonts noto-cjk` | `noto-basic noto-sc` | `noto-sc` is Noto CJK with Simplified Chinese first; it also covers Japanese and Korean |
| `lsblk` | (none) | Use `geom disk list` or `gpart show` (base) |
| `xterm xsetroot xprop xrdb xset` (base) | same names | Packages on FreeBSD |
| `cwm` (base) | `cwm` | |
| `xidle` (base) | `xss-lock` + `xset` | `wmi-idle-lock` picks the right one |
| `sndioctl`, `xbacklight` (base) | `mixer(8)`, `backlight(8)` (base) | `wmi-volume`, `wmi-brightness` |
| xenodm | `xorg` (the full X.Org meta-package) | Start with `startx` |
| (kernel) | `drm-kmod` | amdgpu, i915 and radeonkms modules, plus GPU firmware |

### By hand, once, as root (FreeBSD)

The installer never touches `/etc`. These are the FreeBSD steps it leaves to you; replace `neo` with your user.

```sh
# sudo: the installer needs it (FreeBSD has no sudo in base)
pkg install sudo
visudo                          # uncomment the line: %wheel ALL=(ALL:ALL) ALL
pw groupmod wheel -m neo

# graphics: user in the video group, and the DRM module loaded at boot
pw groupmod video -m neo
sysrc kld_list+=amdgpu          # current AMD, e.g. RX 6600; Intel: i915kms; older AMD: radeonkms
service kld restart             # or reboot

# D-Bus (dunst, copyq and firefox use it)
sysrc dbus_enable=YES
service dbus start
```

Then log in on the console and run `startx`: `~/.xinitrc` starts the session and the chosen WM.
There is no xenodm step; for automatic `startx` at login, add it to your shell profile yourself.

Suspend (`zzz` is in base; the lid needs a sysctl):

```sh
sysctl hw.acpi.lid_switch_state=S3
echo 'hw.acpi.lid_switch_state=S3' >> /etc/sysctl.conf
```

Not done yet, and marked `TODO(freebsd)` in the files:

- Locking before suspend: OpenBSD uses `/etc/apm/suspend`; on FreeBSD `/etc/rc.suspend` (or a devd rule) is the candidate, untested.
- `backlight(8)` as a normal user may need a devfs rule; the `mixer(8)` `+0.10`/`toggle` syntax is unchecked on 15.

Test in a VM first, not on the daily machine.
