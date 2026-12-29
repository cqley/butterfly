import qs.core
import qs.features.notifications
import QtQuick
import Quickshell

Scope {
    id: root
    property string last: ""
    readonly property string now: Audio.sink ? Audio.sink.name : ""

    onNowChanged: settle.restart()

    Connections {
        target: Audio
        function onWatchChanged() { settle.restart() }
    }

    Timer {
        id: settle
        interval: Theme.audioSettle
        onTriggered: {
            if (Audio.watch || root.now === "" || root.now === root.last)
                return
            const first = root.last === ""
            root.last = root.now
            if (!first)
                Notifs.pushSystem("output changed", Audio.deviceName(Audio.sink), false, "audio")
        }
    }
}
