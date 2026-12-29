pragma Singleton
import qs.core
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: root
    property bool open: false
    readonly property bool covered: Compositor.fullscreenOn(root.screenName)
    readonly property string screenName: Theme.shellScreen
    property int selected: 0
    property bool keyNav: false

    readonly property var categories: [
        {
            id: "style",
            label: "style",
            icon: Theme.settingsStylePath,
            page: "SettingsStyle.qml",
            section: 0
        },
        {
            id: "colours",
            label: "colours",
            icon: Theme.settingsColoursPath,
            page: "SettingsColours.qml",
            section: 0
        },
        {
            id: "motion",
            label: "motion",
            icon: Theme.settingsMotionPath,
            page: "SettingsMotion.qml",
            section: 0
        },
        {
            id: "bar",
            label: "bar",
            icon: Theme.settingsIslandPath,
            page: "SettingsBar.qml",
            section: 1
        },
        {
            id: "icons",
            label: "icons",
            icon: Theme.settingsIconsPath,
            page: "SettingsIcons.qml",
            section: 1
        },
        {
            id: "clock",
            label: "clock & calendar",
            icon: Theme.settingsClockPath,
            page: "SettingsClock.qml",
            section: 1
        },
        {
            id: "workspaces",
            label: "workspaces",
            icon: Theme.settingsWorkspacesPath,
            page: "SettingsWorkspaces.qml",
            section: 1
        },
        {
            id: "dashboard",
            label: "dashboard",
            icon: Theme.settingsDashboardPath,
            page: "SettingsDashboard.qml",
            section: 2
        },
        {
            id: "media",
            label: "media",
            icon: Theme.settingsMediaPath,
            page: "SettingsMedia.qml",
            section: 2
        },
        {
            id: "mixer",
            label: "mixer",
            icon: Theme.settingsSlidersPath,
            page: "SettingsMixer.qml",
            section: 2
        },
        {
            id: "launcher",
            label: "launcher",
            icon: Theme.settingsLauncherPath,
            page: "SettingsLauncher.qml",
            section: 2
        },
        {
            id: "notifications",
            label: "notifications",
            icon: Theme.settingsBellPath,
            page: "SettingsNotifications.qml",
            section: 2
        },
        {
            id: "recording",
            label: "recording",
            icon: Theme.settingsRecordPath,
            page: "SettingsRecording.qml",
            section: 3
        },
        {
            id: "system",
            label: "system",
            icon: Theme.settingsSystemPath,
            page: "SettingsSystem.qml",
            section: 3
        }
    ]

    readonly property int n: categories.length
    readonly property int sections: categories[n - 1].section
    readonly property int span: tabY(n - 1) + Theme.settingsSidebarItemH

    function tabY(i) {
        return i * (Theme.settingsSidebarItemH + Theme.settingsSidebarGap) + categories[i].section * Theme.settingsSectionGap
    }

    function move(d) {
        if (n <= 0)
            return
        selected = ((selected + d) % n + n) % n
    }

    onCoveredChanged: if (covered && open) open = false

    onOpenChanged: {
        if (open && covered) {
            open = false
            return
        }
        if (open) {
            keyNav = false
            Modal.claim("settings")
        }
    }

    Component.onCompleted: Modal.register("settings", root)

    IpcHandler {
        target: "settings"
        function toggle(): void { root.open = !root.open }
        function open(): void { root.open = true }
        function close(): void { root.open = false }
        function status(): string { return root.open ? "open " + root.screenName : "closed" }
    }
}
