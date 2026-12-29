import qs.core
import QtQuick

Loader {
    id: root
    property bool sunk: false
    readonly property color lead: root.sunk ? Theme.retroShade : Theme.retroGlint
    readonly property color trail: root.sunk ? Theme.retroGlint : Theme.retroShade

    anchors.fill: parent
    active: Theme.retro

    sourceComponent: Item {
        Rectangle {
            width: parent.width - 1
            height: 1
            color: root.lead
            antialiasing: true
        }

        Rectangle {
            y: 1
            width: 1
            height: parent.height - 2
            color: root.lead
            antialiasing: true
        }

        Rectangle {
            y: parent.height - 1
            width: parent.width
            height: 1
            color: root.trail
            antialiasing: true
        }

        Rectangle {
            x: parent.width - 1
            width: 1
            height: parent.height - 1
            color: root.trail
            antialiasing: true
        }
    }
}
