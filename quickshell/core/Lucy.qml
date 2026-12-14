pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var state: null
    readonly property var workspaces: root.state ? root.state.workspaces : []
    readonly property string monitor: root.state ? root.state.monitor : ""
    readonly property int workspace: root.state ? root.state.workspace : 0
    readonly property bool fullscreen: root.state ? !!root.state.fullscreen : false

    function fullscreenOn(name) {
        const output = root.state?.monitors?.find(m => m.name === name)
        return output?.fullscreen ?? (root.fullscreen && root.monitor === name)
    }

    Process {
        id: stream
        running: Compositor.isLucy
        command: ["lucyctl", "subscribe"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    root.state = JSON.parse(line)
                } catch (e) {}
            }
        }
        onExited: if (Compositor.isLucy) retry.restart()
    }

    Timer {
        id: retry
        interval: Theme.streamRetry
        onTriggered: stream.running = true
    }
}
