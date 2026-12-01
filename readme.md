## ipc

| target | actions |
| --- | --- |
| `launcher` | `toggle` `status` |
| `power` | `toggle` `status` |
| `lock` | `toggle` `status` |
| `wallpaper` | `toggle` `status` |
| `polkit` | `status` |
| `record` | `toggle` `stop` `status` |
| `screenshot` | `toggle` `region` `window` `monitor` `active` `cancel` `status` |
| `network` | `toggle` `power` `indicator` `status` |
| `bluetooth` | `toggle` `power` `status` |
| `mixer` | `toggle` `status` |
| `brightness` | `toggle` `status` (`toggle` opens the mixer) |
| `audio` | `toggle` `status` (`toggle` opens the mixer) |
| `mic` | `toggle` `status` |
| `battery` | `toggle` `ringToggle` `status` |
| `visualizer` | `toggle` `status` |
| `notifications` | `toggle` `clear` `status` |
| `dnd` | `toggle` `status` |
| `settings` | `toggle` `open` `close` `status` |
| `island` | `dash` `week` `calendar` `media` `status` |
| `dashboard` | `toggle` `part <name>` `width <px>` `status` |
| `tray` | `toggle` `status` |
| `workspaces` | `toggle` `place <left\|right\|only>` `style <dots\|bars>` `go <n>` `status` |
| `modal` | `dismiss` `status` |
| `shell` | `toggle` `status` |
| `notch` | `toggle` `status` |

```
quickshell ipc call <target> <action>
```

## dependencies

| for | needs |
| --- | --- |
| shell | `quickshell`, `hyprland` `sway` `niri`, `Inter` (font) |
| network | `nmcli` |
| power menu, lock before sleep | `systemd`, or `elogind` + `dbus-monitor` |
| brightness | `brightnessctl`, `ddcutil` (external monitors) |
| recording | `gpu-screen-recorder`, `wf-recorder` or `wl-screenrec` |
| screenshot | `grim` + `wl-copy` |
| colors | `magick`, `gawk`, `awww` |
| gtk colors | `adw-gtk3` |
| qt colors | `qt6ct` (qt5ct for qt5 apps) |
| visualizer | `cava` (optional) fallback if absent |

## colors

keep colors:

| kind | names |
| --- | --- |
| shells | `bash` `zsh` `fish` |
| terminals | `kitty` `foot` `alacritty` `ghostty` |
| toolkits | `gtk` `qt` |

kitty: add `include ~/.colors/kitty.conf` to `kitty.conf`.

```
~/.config/quickshell/features/wallpaper/colors.sh --hook fish
```

## install

```
curl -s https://raw.githubusercontent.com/cqley/butterfly/main/install.sh | bash
```

### nix

```
nix run github:cqley/butterfly
```

as a module (`nixosModules.default`, `homeManagerModules.default`):

```nix
programs.butterfly.enable = true;
programs.butterfly.live = true; # run ~/.config/quickshell instead of the pinned copy
```

the pinned build runs as `butterfly`, so ipc is `butterfly ipc call <target> <action>`.
