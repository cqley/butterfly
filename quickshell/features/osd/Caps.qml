pragma Singleton
import qs.core
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool on: false
    property bool known: false

    function read(state) {
        const next = state === "1"
        if (root.known && next !== root.on) {
            root.on = next
            Osd.flash("caps")
            return
        }
        root.on = next
        root.known = true
    }

    Process {
        running: !Compositor.isLucy
        stdinEnabled: true
        command: [Quickshell.shellPath("features/osd/caps.sh"), String(Theme.osdCapsPoll)]
        stdout: SplitParser { onRead: line => root.read(line) }
    }
}
