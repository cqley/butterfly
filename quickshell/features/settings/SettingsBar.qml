import qs.core
import QtQuick

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: Theme.settingsGroupGap

    SettingsGroup {
        SettingsRow {
            label: "wide bar"
            token: "wide"

            SettingsToggle {
                checked: Theme.wide
                onToggled: on => {
                    Cfg.set("wide", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "notch mode"
            token: "notch"
            off: Theme.retro ? "off in retro mode" : Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.notch
                onToggled: on => {
                    Cfg.set("notch", on)
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "width"
            token: Theme.wide ? "wideW" : "w"
            value: (Theme.wide ? Theme.wideW : Theme.w) + " px"

            SettingsSlider {
                from: Theme.wide ? 300 : 40
                to: Theme.wide ? 1900 : 160
                step: Theme.wide ? 2 : 1
                value: Theme.wide ? Theme.wideW : Theme.w
                onMoved: v => Theme.wide ? Cfg.set("wideW", 2 * Math.round(v / 2)) : Cfg.set("w", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "text edge distance"
            token: "wideInset"
            value: Theme.wideInset + " px"
            visible: Theme.wide

            SettingsSlider {
                from: Theme.wideInsetMin
                to: Theme.wideInsetMax
                step: 1
                value: Theme.wideInset
                onMoved: v => Cfg.set("wideInset", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "height"
            token: "h"
            value: Theme.h + " px"

            SettingsSlider {
                from: 20
                to: 48
                step: 1
                value: Theme.h
                onMoved: v => Cfg.set("h", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "side padding"
            token: "pad"
            value: Theme.pad + " px"
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSlider {
                from: 4
                to: 40
                step: 1
                value: Theme.pad
                onMoved: v => Cfg.set("pad", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "gap from the screen edge"
            token: "gap"
            value: Theme.gap + " px"
            off: Theme.notch ? "off in notch mode" : ""

            SettingsSlider {
                from: 0
                to: 24
                step: 1
                value: Theme.gap
                onMoved: v => Cfg.set("gap", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "pop-out width"
            token: "islandPopW"
            value: Theme.islandPopW + " px"

            SettingsSlider {
                from: 0
                to: 40
                step: 1
                value: Theme.islandPopW
                onMoved: v => Cfg.set("islandPopW", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "pop-out height"
            token: "islandPopH"
            value: Theme.islandPopH + " px"

            SettingsSlider {
                from: 0
                to: 24
                step: 1
                value: Theme.islandPopH
                onMoved: v => Cfg.set("islandPopH", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "pop-out drop"
            token: "islandPopDrop"
            value: Theme.islandPopDrop + " px"
            off: Theme.notch ? "off in notch mode" : ""

            SettingsSlider {
                from: 0
                to: 20
                step: 1
                value: Theme.islandPopDrop
                onMoved: v => Cfg.set("islandPopDrop", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "hover target growth"
            token: "islandHitGrow"
            value: Theme.islandHitGrow + " px"

            SettingsSlider {
                from: 0
                to: 20
                step: 1
                value: Theme.islandHitGrow
                onMoved: v => Cfg.set("islandHitGrow", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }
    }
}
