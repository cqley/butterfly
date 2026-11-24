pragma Singleton
import qs.core
import qs.ui
import qs.features.lock
import QtQuick
import Quickshell

Menu {
    id: root
    name: "power"
    readonly property var items: [
        { dx: 0, act: () => Locker.lock(false), icon: Theme.lockGlyphPath },
        { dx: 0, cmd: root.logind("suspend"), icon: Theme.pwSuspendPath },
        { dx: 0, cmd: Compositor.logoutCmd, icon: Theme.pwLogoutPath },
        { dx: -1, cmd: root.logind("reboot"), icon: Theme.pwRebootPath },
        { dx: 0, cmd: root.logind("poweroff"), icon: Theme.pwOffPath }
    ]

    function logind(verb) {
        return ["sh", "-c", "command -v systemctl >/dev/null && exec systemctl \"$1\"; exec loginctl \"$1\"", "sh", verb]
    }

    function run(i) {
        if (i < 0 || i >= items.length)
            return
        root.open = false
        if (items[i].act)
            items[i].act()
        else
            Quickshell.execDetached(items[i].cmd)
    }
}
