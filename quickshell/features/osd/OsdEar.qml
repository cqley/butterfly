import qs.core
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property real size: 0
    property real lap: 0
    property real cover: 0
    property bool mirror: false
    property color tone: Theme.osdFill
    readonly property real span: root.size + root.lap

    visible: root.size > 0 && root.cover > 0
    width: Math.max(0, Math.min(root.span, root.cover))
    height: root.size
    clip: true

    Shape {
        width: root.span
        height: root.size
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.tone

            PathSvg {
                path: root.mirror
                    ? "M0 0H" + root.span + "A" + root.size + " " + root.size + " 0 0 0 " + root.lap + " " + root.size + "H0Z"
                    : "M0 0H" + root.span + "V" + root.size + "H" + root.size + "A" + root.size + " " + root.size + " 0 0 0 0 0Z"
            }
        }
    }
}
