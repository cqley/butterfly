import "../core"
import QtQuick

Item {
    Rectangle {
        anchors.fill: parent
        color: Theme.retroEdge ? Theme.retroShadow : Theme.retroFace
        antialiasing: true
    }

    Rectangle {
        width: parent.width - 1
        height: parent.height - 1
        color: Theme.retroFace
        antialiasing: true
    }

    Rectangle {
        x: 1
        y: 1
        width: parent.width - 2
        height: parent.height - 2
        color: Theme.retroEdge ? Theme.retroDark : Theme.retroLight
        antialiasing: true
    }

    Rectangle {
        x: 1
        y: 1
        width: parent.width - 3
        height: parent.height - 3
        color: Theme.retroLight
        antialiasing: true
    }

    Rectangle {
        x: 2
        y: 2
        width: parent.width - 4
        height: parent.height - 4
        color: Theme.retroFace
        antialiasing: true
    }
}
