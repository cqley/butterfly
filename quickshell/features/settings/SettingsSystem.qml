import qs.core
import QtQuick
import Quickshell

Column {
    id: root
    readonly property var screens: Quickshell.screens.map(s => s.name)
    readonly property var languages: ["en", "ja", "zh"]

    width: parent ? parent.width : 0
    spacing: Settings.tabY(3) - Theme.settingsSidebarItemH - Theme.settingsSidebarGap - 2 * Theme.settingsRowH

    SettingsGroup {
        title: "display"

        SettingsRow {
            label: "monitor"
            token: "screen"

            SettingsSegmented {
                options: root.screens
                current: Math.max(0, root.screens.indexOf(Theme.screen))
                onPicked: i => {
                    Cfg.set("screen", root.screens[i])
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "language"
            token: "language"

            SettingsSegmented {
                options: ["english", "日本語", "中文"]
                current: root.languages.indexOf(Theme.language)
                onPicked: i => {
                    Cfg.set("language", root.languages[i])
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        title: "reset"

        SettingsRow {
            label: "reset everything to defaults"
            value: Cfg.count === 0 ? "nothing changed" : Cfg.count + " changed"
            showArrow: Cfg.count > 0
            onActivated: {
                Cfg.clearAll()
                Cfg.flush()
            }
        }
    }
}
