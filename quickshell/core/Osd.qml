pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool open: false
    property string kind: "volume"
    property real bright: 0

    Component.onCompleted: Modal.register("osd", root)
    onOpenChanged: if (!root.open) linger.stop()

    function flash(kind) {
        if (Modal.sealed || Modal.base === "polkit")
            return
        root.kind = kind
        root.open = true
        linger.restart()
    }

    Timer {
        id: linger
        interval: Theme.osdLinger
        onTriggered: root.open = false
    }
}
