import qs.core
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    property int size: Theme.dashGlyph
    property color ink: Theme.accent
    property real wash: 1
    property bool fill: false
    property var paths: []
    property var strokePaths: []
    property var strokeLit: []
    property bool cut: false
    property real cutR: 0
    property real cutOpacity: 1
    property real zoom: 1
    property point cutAt: Qt.point(0, 0)
    readonly property color tint: Theme.mix(Theme.bg, root.ink, root.wash)

    width: root.size
    height: root.size

    Behavior on ink {
        ColorAnimation { duration: Theme.glide; easing.type: Theme.ease }
    }

    Item {
        id: hole
        width: root.size
        height: root.size
        visible: false
        layer.enabled: root.cut

        Rectangle {
            x: root.cutAt.x - root.cutR
            y: root.cutAt.y - root.cutR
            width: 2 * root.cutR
            height: width
            radius: width / 2
            antialiasing: true
            opacity: root.cutOpacity
            transform: Scale {
                origin.x: root.size / 2 - root.cutAt.x + root.cutR
                origin.y: root.size / 2 - root.cutAt.y + root.cutR
                xScale: root.zoom
                yScale: root.zoom
            }
        }
    }

    Item {
        width: root.size
        height: root.size
        layer.enabled: root.cut
        layer.effect: MultiEffect {
            maskEnabled: true
            maskInverted: true
            maskSource: hole
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Repeater {
            model: root.paths

            Shape {
                required property string modelData
                x: (root.size - Theme.iconGrid) / 2
                y: (root.size - Theme.iconGrid) / 2
                width: Theme.iconGrid
                height: Theme.iconGrid
                transformOrigin: Item.Center
                scale: root.zoom * root.size / Theme.iconGrid
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: root.fill ? -1 : Theme.glyphStroke(root.size)
                    strokeColor: root.ink
                    fillColor: root.fill ? root.ink : "transparent"
                    fillRule: ShapePath.WindingFill
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin

                    PathSvg { path: modelData }
                }
            }
        }

        Repeater {
            model: root.strokePaths

            Shape {
                required property string modelData
                required property int index
                opacity: root.strokeLit[index] === false ? 0 : 1
                visible: opacity > 0.004
                x: (root.size - Theme.iconGrid) / 2
                y: (root.size - Theme.iconGrid) / 2
                width: Theme.iconGrid
                height: Theme.iconGrid
                transformOrigin: Item.Center
                scale: root.zoom * root.size / Theme.iconGrid
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: Theme.glyphStroke(root.size)
                    strokeColor: root.ink
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin

                    PathSvg { path: modelData }
                }

                Behavior on opacity {
                    NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
                }
            }
        }
    }
}
