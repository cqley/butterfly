# butterfly

## install

```
curl -s https://raw.githubusercontent.com/cqley/butterfly/main/install.sh | bash
```

nix, without installing:

```
nix run github:cqley/butterfly
```

nix, as a module (`nixosModules.default` or `homeManagerModules.default`):

```nix
programs.butterfly.enable = true;
programs.butterfly.live = true; # run ~/.config/quickshell instead of the pinned copy
```

## needs

| feature                       | needs                                                       |
| ----------------------------- | ----------------------------------------------------------- |
| shell                         | `quickshell`, `Inter` font                                  |
| wifi                          | `nmcli`                                                     |
| brightness                    | `brightnessctl`, `ddcutil` for external monitors            |
| screenshots                   | `grim`, `wl-copy`                                           |
| recording                     | one of `gpu-screen-recorder`, `wf-recorder`, `wl-screenrec` |
| wallpaper and colors          | `awww`, `magick`, `gawk`                                    |
| gtk and qt colors             | `adw-gtk3`, `qt6ct` (`qt5ct` for qt5 apps)                  |
| power menu, lock before sleep | `systemd`, or `elogind` and `dbus-monitor`                  |
| usb notifications             | `udevadm`                                                   |
| power profiles                | `power-profiles-daemon`                                     |
| visualizer                    | `cava`, has a fallback without it                           |
| retro mode                    | `Courier Prime` font                                        |
| japanese                      | a japanese font, like `Noto Sans CJK JP`                    |

## controls

```
quickshell ipc call <target> <action>
```

the pinned nix build uses `butterfly ipc call` instead.

**menus**

| target                                                    | actions                          |
| --------------------------------------------------------- | -------------------------------- |
| `launcher` `power` `wallpaper` `mixer` `tray` `dashboard` | `toggle`                         |
| `network`                                                 | `toggle` `power` `indicator`     |
| `bluetooth`                                               | `toggle` `power`                 |
| `notifications`                                           | `toggle` `clear`                 |
| `settings`                                                | `toggle` `open` `close`          |
| `island`                                                  | `dash` `week` `calendar` `media` |
| `modal`                                                   | `dismiss`, closes any open menu  |

**system**

| target             | actions                                                |
| ------------------ | ------------------------------------------------------ |
| `lock` `mic` `dnd` | `toggle`                                               |
| `audio`            | `up` `down` `mute`                                     |
| `brightness`       | `up` `down`                                            |
| `battery`          | `toggle` `ringToggle` `profile`                        |
| `screenshot`       | `toggle` `region` `window` `monitor` `active` `cancel` |
| `record`           | `toggle` `stop`                                        |

**look**

| target                              | actions                                                            |
| ----------------------------------- | ------------------------------------------------------------------ |
| `shell` `notch` `wide` `visualizer` | `toggle`                                                           |
| `workspaces`                        | `toggle` `go <n>` `place <left\|right\|only>` `style <dots\|bars>` |

every target except `audio` and `brightness` also has `status`

## colors

keep colors:

| kind      | names                                |
| --------- | ------------------------------------ |
| shells    | `bash` `zsh` `fish`                  |
| terminals | `kitty` `foot` `alacritty` `ghostty` |
| toolkits  | `gtk` `qt`                           |

kitty: add `include ~/.colors/kitty.conf` to `kitty.conf`.

```
~/.config/quickshell/features/wallpaper/colors.sh --hook fish
```
