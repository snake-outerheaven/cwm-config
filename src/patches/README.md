# patches

The diffs that turn the upstream sources into the `src/dwm/` and `src/st/` trees of this repository.

## dwm 6.4

| File | What it is |
|---|---|
| `dwm/dwm-neo-6.4.diff` | **Everything at once**: dwm 6.4 → the current `src/dwm/` tree (without `config.h`) |
| `dwm/dwm-pertag-6.4.diff` | Original pertag |
| `dwm/dwm-vanitygaps-6.4.diff` | Original vanitygaps |
| `dwm/dwm-attachbottom-6.3.diff` | Original attachbottom (1 hunk adjusted by hand) |
| `dwm/dwm-swallow-6.3.diff` | Original swallow (3 hunks adjusted by hand) |
| `dwm/dwm-togglefullscreen-6.3.diff` | Original togglefullscreen |
| `dwm/dwm-systray-6.3.diff` | systray (bakkeby/patches version); 3 `dwm.c` hunks redone by hand (prototypes and `destroynotify`, because of swallow) and the 4 options in `config.h` |
| `dwm/dwm-cyclelayouts-6.3.diff` | cyclelayouts (bakkeby/patches); keys `Alt+Ctrl+,` and `Alt+Ctrl+.` in `config.h` |
| `dwm/dwm-gaps-like-i3.diff` | `config.h` only: every gap at 6 px, the same as `gaps inner 6` in the i3 config (was 20/10 inner, 10/30 outer) |

hide_vacant_tags, movestack, scratchpad and autostart were written by hand; they are only in the combined diff.
The combined diff does **not** include systray and cyclelayouts yet: apply both on top of it.
Comments in the tree were translated to English after these diffs were made.

```sh
# reapply on a clean dwm 6.4
cd dwm-6.4 && patch -p1 < ../patches/dwm/dwm-neo-6.4.diff
cp config.def.h config.h    # then set font, colors and tags
```

## st 0.9.3

Base: [st-flexipatch](https://github.com/bakkeby/st-flexipatch), commit `9c733c4`.

| File | What it is |
|---|---|
| `st/st-neo-flexipatch-9c733c4.diff` | `patches.h` switched on, colors, alacritty-style zoom, 10 000 lines of history |

```sh
git clone https://github.com/bakkeby/st-flexipatch && cd st-flexipatch
git checkout 9c733c4 && cp patches.def.h patches.h
patch -p1 < ../patches/st/st-neo-flexipatch-9c733c4.diff
```

The colors in `src/st/config.h` and `src/dwm/config.h` were changed to the calm palette afterwards.
