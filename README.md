# cwm-config — `i3` branch

An OpenBSD desktop with **i3**. The base is the default i3 and i3status configuration exactly
as OpenBSD installs it (with the patches from the `x11/i3` and `x11/i3status` ports). On top of
that come only the calm Tango palette from cwm-config (background `#262626`, accent `#729fcf`),
the Go Mono font and what OpenBSD needs done differently. cwm stays on the `main` branch.

Packages checked in the ports tree: `i3-4.25.1`, `i3status-2.15`, `dmenu-5.4`.

## Install

```sh
git clone -b i3 https://github.com/snake-outerheaven/cwm-config ~/cwm-config
cd ~/cwm-config
sh install.sh -n    # dry run
sh install.sh       # install and apply with stow
```

`~/.xinitrc` starts D-Bus, the `~/.Xresources` colors, the wallpaper (feh), the auto lock
(xidle + i3lock after 5 idle minutes) and ends in `exec i3`.
dunst and CopyQ start from the `exec` lines at the end of `~/.config/i3/config`.

## Changes from the i3 defaults

| File | Change | Why |
|---|---|---|
| `~/.config/i3/config` | `font pango:Go Mono 10` | Same font as cwm-config |
| | `dex` commented out | No OpenBSD port |
| | Volume keys use `sndioctl` | The default uses `pactl` (PulseAudio); OpenBSD has sndio in base |
| | `dmenu_run` in the calm colors | |
| | Window and bar colors (`client.*`, `bar { colors }`) | Calm Tango palette |
| | `exec i3-config-wizard` removed | The config already exists |
| | `position top` in `bar` | Bar at the top, like dwm's (i3 puts it at the bottom) |
| | `gaps inner 6` | A small gap between windows, like `gap 6` in cwm |
| | `Print` / `Super+Print` | Screenshot of the whole screen / an area (scrot), saved to `~/Downloads`, as in cwm |
| | `Super+v` CopyQ, `Super+Shift+x` lock (i3lock) | Same keys as cwm; vertical split moved to `Super+Shift+v` |
| | `default_border pixel 2` | No title bars, just the border (tabs remain in stacked and tabbed layouts) |
| `~/.config/i3status/config` | Minimal: free space on `/home`, load, temperature, battery (`apm`), volume and `dd/mm HH:MM`, no network | Only the system essentials |

Keys: the i3 defaults, but with `Super` (`set $mod Mod4`) instead of `Alt`, as in cwm.
The main ones are `Super+Enter` terminal, `Super+d` dmenu, `Super+Shift+q` close, `Super+1..0`
workspaces, `Super+Shift+1..0` move the window, `Super+h`/`Super+Shift+v` split, `Super+s`/`w`/`e`
stacked, tabbed, split, `Super+Shift+space` floating, `Super`+drag moves a floating window,
`Super+r` resize, `Super+Shift+r` restart and `Super+Shift+e` exit. Full reference:
<https://i3wm.org/docs/userguide.html>.

## Other packages in the repo

`x11`, `dunst`, `copyq`, `gtk`, `tmux`, `cmus`, `mpv` and `zathura` are the same as on `main`
(with comments translated to English). Apply by hand: `stow --no-folding i3 x11` (and the
others); undo with `stow -D i3`.
