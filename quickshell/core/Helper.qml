import QtQuick
import Quickshell.Io

Process {
    id: root
    property bool wanted: true
    property real born: 0

    running: root.wanted

    onStarted: root.born = Date.now()
    onExited: if (Date.now() - root.born > Theme.helperRetry) root.again.restart()

    readonly property Timer again: Timer {
        interval: Theme.helperRetry
        onTriggered: if (root.wanted) root.running = true
    }
}
