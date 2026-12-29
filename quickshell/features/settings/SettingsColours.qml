import qs.core
import QtQuick

Column {
    id: root
    readonly property string primaryHex: Theme.isHex(Theme.primaryOverride) ? Theme.primaryOverride.toLowerCase() : ""
    readonly property string accentHex: Theme.isHex(Theme.accentOverride) ? Theme.accentOverride.toLowerCase() : ""

    function swatchOf(list, hex) {
        return hex === "" ? 0 : list.findIndex((c, i) => i > 0 && String(c).toLowerCase() === hex)
    }

    function store(key, value) {
        if (value === "")
            Cfg.clear(key)
        else
            Cfg.set(key, value)
        Cfg.flush()
    }

    width: parent ? parent.width : 0
    spacing: Theme.settingsGroupGap

    SettingsGroup {
        SettingsRow {
            label: "primary colour"
            token: Theme.primaryKey
            value: root.primaryHex === "" ? "auto" : root.primaryHex

            SettingsColorDots {
                colors: Theme.primarySwatches
                autoIndex: 0
                current: root.swatchOf(Theme.primarySwatches, root.primaryHex)
                onPicked: i => root.store(Theme.primaryKey, i === 0 ? "" : String(Theme.primarySwatches[i]).toLowerCase())
            }
        }

        SettingsRow {
            label: "custom colour"

            SettingsField {
                placeholder: "#rrggbb"
                limit: 7
                text: root.primaryHex
                onCommitted: t => {
                    const v = t.trim().toLowerCase()
                    if (v === "" || Theme.isHex(v))
                        root.store(Theme.primaryKey, v)
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "accent colour"
            token: "accent"
            value: root.accentHex === "" ? "auto" : root.accentHex

            SettingsColorDots {
                colors: Theme.accentSwatches
                autoIndex: 0
                current: root.swatchOf(Theme.accentSwatches, root.accentHex)
                onPicked: i => root.store("accent", i === 0 ? "" : String(Theme.accentSwatches[i]).toLowerCase())
            }
        }

        SettingsRow {
            label: "custom colour"

            SettingsField {
                placeholder: "#rrggbb"
                limit: 7
                text: root.accentHex
                onCommitted: t => {
                    const v = t.trim().toLowerCase()
                    if (v === "" || Theme.isHex(v))
                        root.store("accent", v)
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "white clock"
            token: "whiteClock"
            off: Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.whiteClock
                onToggled: on => {
                    Cfg.set("whiteClock", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "white knobs"
            token: "whiteKnobs"
            off: Theme.retro ? "off in retro mode" : Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.whiteKnobs
                onToggled: on => {
                    Cfg.set("whiteKnobs", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "white settings text"
            token: "whiteText"
            off: Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.whiteText
                onToggled: on => {
                    Cfg.set("whiteText", on)
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "wallpaper folder"
            token: "wallPath"

            SettingsField {
                width: Theme.settingsPathW
                placeholder: "~/pictures/wallpaper"
                text: Theme.wallPathShort
                onCommitted: t => root.store("wallPath", t.trim())
            }
        }
    }
}
