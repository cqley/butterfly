pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var monitors: []
    property var current: ({})
    readonly property var focused: root.monitors.find(m => m.active) || null
    readonly property var tags: root.focused ? root.focused.tags : []
    readonly property int tag: root.focused ? root.current[root.focused.name] || 0 : 0
    readonly property var shown: root.focused ? root.focused.active_tags.concat(root.tag) : []
    readonly property string mode: root.focused ? root.focused.keymode : ""

    function apply(list) {
        const next = {}
        for (const m of list) {
            const held = root.current[m.name] || 0
            const shown = m.active_tags.filter(t => t > 0)
            next[m.name] = shown.length === 0 || shown.indexOf(held) >= 0 ? held : shown[0]
        }
        root.current = next
        root.monitors = list
    }

    Process {
        id: stream
        running: Compositor.isMango
        command: ["mmsg", "watch", "all-monitors"]
        stdout: SplitParser {
            onRead: line => {
                const d = Compositor.parseJson(line)
                if (d && d.monitors)
                    root.apply(d.monitors)
            }
        }
        onExited: if (Compositor.isMango) retry.restart()
    }

    Timer {
        id: retry
        interval: Theme.streamRetry
        onTriggered: stream.running = true
    }
}
