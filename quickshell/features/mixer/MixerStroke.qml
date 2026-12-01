import qs.core
import QtQuick
import QtQuick.Shapes

ShapePath {
    id: root
    property bool on: true
    property color ink: Theme.fg
    property real line: Theme.audioIconStroke
    property real lit: root.on ? 1 : 0

    strokeWidth: root.lit > 0 ? root.line : -1
    strokeColor: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, root.ink.a * root.lit)
    fillColor: "transparent"
    capStyle: ShapePath.RoundCap

    Behavior on lit {
        NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
    }
}
