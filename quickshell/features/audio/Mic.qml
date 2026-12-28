pragma Singleton
import qs.core
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property var node: Audio.source
    readonly property bool muted: Audio.inMuted
    readonly property var taps: Theme.micDotOn
        ? Pipewire.linkGroups.values.filter(g => g.target?.type === PwNodeType.AudioInStream && g.source && !g.source.isSink && !g.source.isStream)
        : []
    readonly property bool used: root.taps.some(g => g.state === PwLinkState.Active)

    function toggle() {
        Audio.toggleMute(1)
    }

    PwObjectTracker {
        objects: root.taps
    }

    IpcHandler {
        target: "mic"
        function toggle(): void {
            root.toggle()
            Osd.flash("mic")
        }
        function status(): string {
            if (!root.node)
                return "no source"
            return root.muted ? "muted" : "live"
        }
    }
}
