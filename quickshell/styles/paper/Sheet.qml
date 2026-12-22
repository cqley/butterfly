import qs.core
import QtQuick

Item {
    id: root
    property point origin: Qt.point(root.x, root.y)
    property color face: Theme.paperFace
    property vector2d tear: Qt.vector2d(Theme.paperTear, Theme.paperTear)
    property vector2d throwBy: Theme.paperThrow
    property real soft: Theme.paperSoft
    property real crease: 0

    visible: Theme.paper

    Loader {
        anchors.fill: parent
        anchors.margins: -Theme.paperBleed
        active: Theme.paper
        sourceComponent: fx
    }

    Component {
        id: fx

        ShaderEffect {
            fragmentShader: Qt.resolvedUrl("torn.qsb")
            property vector2d itemSize: Qt.vector2d(width, height)
            property vector2d origin: Qt.vector2d(root.origin.x, root.origin.y)
            property vector2d tear: root.tear
            property vector2d throwBy: root.throwBy
            property real bleed: Theme.paperBleed
            property real soft: root.soft
            property real shade: Theme.shadowOn ? Theme.shadowOpacity : 0
            property real crease: root.crease
            property color face: root.face
            property color dusk: Theme.paperShadow
        }
    }
}
