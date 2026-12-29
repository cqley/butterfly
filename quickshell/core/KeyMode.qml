pragma Singleton
import QtQuick
import Quickshell
import Quickshell.I3

Singleton {
    id: root

    property string swayMode: ""
    readonly property string raw: Compositor.isMango ? Mango.mode : root.swayMode
    readonly property string mode: root.raw === "default" ? "" : root.raw
    property string label: ""
    readonly property int span: Math.min(Theme.wsModeMaxW, Math.ceil(ink.advanceWidth))

    onModeChanged: if (root.mode !== "") root.label = root.mode

    TextMetrics {
        id: ink
        text: root.label
        font.family: Theme.font
        font.pixelSize: Theme.fsS
        font.weight: Font.Medium
    }

    I3IpcListener {
        subscriptions: Compositor.isSway ? ["mode"] : []
        onIpcEvent: event => {
            const d = Compositor.parseJson(event.data)
            if (d && d.change !== undefined)
                root.swayMode = d.change
        }
    }
}
