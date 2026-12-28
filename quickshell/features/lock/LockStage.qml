import qs.core
import QtQuick

Item {
    id: root
    property string text: Theme.clockText(Locker.now)
    property bool sealed: false

    anchors.fill: parent

    Component.onCompleted: if (root.sealed) Locker.stages++
    Component.onDestruction: if (root.sealed) Locker.stages--

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onPressed: if (!root.sealed) keys.forceActiveFocus()
    }

    LockWall {
        id: wall
        async: false
    }

    Clock {
        t: 1
        to: Qt.point(root.width / 2, root.height / 2 + Theme.lockerClockOffsetY)
        from: to
        wall: wall.glass
        text: root.text
    }

    function follow() {
        pill.follow()
    }

    LockPill {
        id: pill
    }

    Item {
        id: keys
        focus: !root.sealed
        Keys.onPressed: event => {
            Locker.key(event)
            event.accepted = true
        }
        Component.onCompleted: if (!root.sealed) keys.forceActiveFocus()
    }
}
