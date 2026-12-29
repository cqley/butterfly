import qs.core
import QtQuick

Column {
    id: root

    readonly property var sides: ["left", "right"]

    width: parent ? parent.width : 0
    spacing: Theme.settingsGroupGap

    SettingsGroup {
        SettingsRow {
            label: "wifi"
            token: "wifiOn"

            SettingsToggle {
                checked: Theme.wifiOn
                onToggled: on => {
                    Cfg.set("wifiOn", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.wifiOn

            SettingsRow {
                label: "wifi side"
                token: "wifiPlace"

                SettingsSegmented {
                    options: root.sides
                    current: Math.max(0, root.sides.indexOf(Theme.wifiPlace))
                    onPicked: i => {
                        Cfg.set("wifiPlace", root.sides[i])
                        Cfg.flush()
                    }
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "battery"
            token: "batOn"

            SettingsToggle {
                checked: Theme.batOn
                onToggled: on => {
                    Cfg.set("batOn", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.batOn

            SettingsRow {
                label: "battery side"
                token: "batPlace"

                SettingsSegmented {
                    options: root.sides
                    current: Math.max(0, root.sides.indexOf(Theme.batPlace))
                    onPicked: i => {
                        Cfg.set("batPlace", root.sides[i])
                        Cfg.flush()
                    }
                }
            }
        }

        SettingsRow {
            label: "charge ring"
            token: "batRingEnabled"
            off: Theme.notch ? "off in notch mode" : Theme.wide ? "off in wide mode" : ""

            SettingsToggle {
                checked: Theme.batRingEnabled
                onToggled: on => {
                    Cfg.set("batRingEnabled", on)
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "mic in use dot"
            token: "micDotOn"

            SettingsToggle {
                checked: Theme.micDotOn
                onToggled: on => {
                    Cfg.set("micDotOn", on)
                    Cfg.flush()
                }
            }
        }

        SettingsFold {
            shown: Theme.micDotOn

            SettingsRow {
                label: "mic in use side"
                token: "micDotPlace"

                SettingsSegmented {
                    options: root.sides
                    current: Math.max(0, root.sides.indexOf(Theme.micDotPlace))
                    onPicked: i => {
                        Cfg.set("micDotPlace", root.sides[i])
                        Cfg.flush()
                    }
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "muted mic side"
            token: "micPlace"

            SettingsSegmented {
                options: root.sides
                current: Math.max(0, root.sides.indexOf(Theme.micPlace))
                onPicked: i => {
                    Cfg.set("micPlace", root.sides[i])
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "recording dot side"
            token: "recPlace"

            SettingsSegmented {
                options: root.sides
                current: Math.max(0, root.sides.indexOf(Theme.recPlace))
                onPicked: i => {
                    Cfg.set("recPlace", root.sides[i])
                    Cfg.flush()
                }
            }
        }
    }
}
