import qs.core
import QtQuick

Item {
    id: root
    property color tone: Theme.festGold
    property color rim: root.tone
    property bool full: true

    Rectangle {
        x: Theme.mid(root.width, width)
        y: -height
        width: Theme.baubleCapW
        height: Theme.baubleCapH
        color: root.full ? Theme.mix(root.tone, Theme.black, Theme.baubleCapShade) : root.rim
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        antialiasing: true
        color: root.full ? root.tone : "transparent"
        border.width: root.full ? 0 : 1
        border.color: root.rim
    }

    Rectangle {
        x: Theme.baubleShineAt
        y: Theme.baubleShineAt
        width: Theme.baubleShine
        height: width
        radius: width / 2
        antialiasing: true
        visible: root.full
        color: Qt.rgba(1, 1, 1, Theme.baubleShineInk)
    }
}
