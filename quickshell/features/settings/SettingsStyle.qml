import qs.core
import QtQuick

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: Theme.settingsGroupGap

    SettingsGroup {
        SettingsRow {
            label: "retro"
            token: "retro"

            SettingsToggle {
                checked: Theme.retro
                onToggled: on => {
                    Cfg.set("retro", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.retro

            SettingsRow {
                label: "dark border"
                token: "retroEdge"

                SettingsToggle {
                    checked: Theme.retroEdge
                    onToggled: on => {
                        Cfg.set("retroEdge", on)
                        Cfg.flush()
                    }
                }
            }
        }

        SettingsRow {
            label: "paper"
            token: "paper"
            off: Theme.retro ? "off in retro mode" : ""

            SettingsToggle {
                checked: Theme.paper
                onToggled: on => {
                    Cfg.set("paper", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "glass"
            token: "glass"
            off: Theme.retro ? "off in retro mode" : Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.glass
                onToggled: on => {
                    Cfg.set("glass", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.glass

            SettingsRow {
                label: "glass tint"
                token: "glassTint"
                value: Math.round(Theme.glassTint * 100) + "%"

                SettingsSlider {
                    from: 0
                    to: 1
                    step: 0.05
                    value: Theme.glassTint
                    onMoved: v => Cfg.set("glassTint", Math.round(v * 100) / 100)
                    onCommitted: Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "japanese"
            token: "japanese"

            SettingsToggle {
                checked: Theme.japanese
                onToggled: on => {
                    Cfg.set("japanese", on)
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "corner rounding"
            token: "radius"
            value: Theme.radius + " px"
            off: Theme.retro ? "off in retro mode" : Theme.paper ? "off in paper mode" : ""

            SettingsSlider {
                from: 0
                to: 40
                step: 1
                value: Theme.radius
                onMoved: v => Cfg.set("radius", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "font size"
            token: "fontScale"
            value: Math.round(Theme.fontScale * 100) + "%"

            SettingsSlider {
                from: 0.8
                to: 1.4
                step: 0.05
                value: Theme.fontScale
                onMoved: v => Cfg.set("fontScale", Math.round(v * 100) / 100)
                onCommitted: Cfg.flush()
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "drop shadow"
            token: "shadowOn"
            off: Theme.retro ? "off in retro mode" : ""

            SettingsToggle {
                checked: Theme.shadowOn
                onToggled: on => {
                    Cfg.set("shadowOn", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.shadowOn

            SettingsRow {
                label: "shadow strength"
                token: "shadowOpacity"
                value: Math.round(Theme.shadowOpacity * 100) + "%"

                SettingsSlider {
                    from: 0
                    to: 1
                    step: 0.02
                    value: Theme.shadowOpacity
                    onMoved: v => Cfg.set("shadowOpacity", Math.round(v * 100) / 100)
                    onCommitted: Cfg.flush()
                }
            }

            SettingsRow {
                label: "shadow blur"
                token: "shadowBlur"
                off: Theme.paper ? "off in paper mode" : ""
                value: Theme.shadowBlur + " px"

                SettingsSlider {
                    from: 8
                    to: 60
                    step: 1
                    value: Theme.shadowBlur
                    onMoved: v => Cfg.set("shadowBlur", Math.round(v))
                    onCommitted: Cfg.flush()
                }
            }

            SettingsRow {
                label: "shadow spread"
                token: "shadowSpread"
                off: Theme.paper ? "off in paper mode" : ""
                value: Theme.shadowSpread + " px"

                SettingsSlider {
                    from: 0
                    to: 20
                    step: 1
                    value: Theme.shadowSpread
                    onMoved: v => Cfg.set("shadowSpread", Math.round(v))
                    onCommitted: Cfg.flush()
                }
            }

            SettingsRow {
                label: "shadow lift"
                token: "shadowOffsetY"
                off: Theme.paper ? "off in paper mode" : ""
                value: Theme.shadowOffsetY + " px"

                SettingsSlider {
                    from: 0
                    to: 12
                    step: 1
                    value: Theme.shadowOffsetY
                    onMoved: v => Cfg.set("shadowOffsetY", Math.round(v))
                    onCommitted: Cfg.flush()
                }
            }

            SettingsRow {
                label: "edge shadow"
                token: "shadowContact"
                off: Theme.paper ? "off in paper mode" : ""
                value: Math.round(Theme.shadowContact * 100) + "%"

                SettingsSlider {
                    from: 0
                    to: 1
                    step: 0.05
                    value: Theme.shadowContact
                    onMoved: v => Cfg.set("shadowContact", Math.round(v * 100) / 100)
                    onCommitted: Cfg.flush()
                }
            }
        }
    }
}
