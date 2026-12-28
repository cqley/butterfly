import qs.core
import QtQuick
import QtQuick.Shapes

Shape {
    id: root
    property string path: ""
    property string cradle: ""
    property bool filled: false
    property int waves: 0
    property bool slashed: false
    property color ink: Theme.fg
    property bool snap: false
    readonly property real line: Theme.glyphStroke(Theme.osdIcon)

    width: Theme.iconGrid
    height: Theme.iconGrid
    scale: Theme.osdIcon / Theme.iconGrid
    transformOrigin: Item.TopLeft
    preferredRendererType: Shape.CurveRenderer

    component Stroke: ShapePath {
        id: stroke
        property bool on: true
        property real lit: stroke.on ? 1 : 0
        strokeWidth: stroke.lit > 0 ? root.line : -1
        strokeColor: Qt.rgba(root.ink.r, root.ink.g, root.ink.b, root.ink.a * stroke.lit)
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin

        Behavior on lit {
            NumberAnimation { duration: root.snap ? 0 : Theme.glide; easing.type: Theme.ease }
        }
    }

    Stroke {
        on: !root.filled
        fillColor: root.filled ? root.ink : "transparent"
        PathSvg { path: root.path }
    }

    Stroke {
        on: root.cradle !== ""
        PathSvg { path: root.cradle }
    }

    Stroke {
        on: root.waves >= 1
        PathSvg { path: Theme.audioWave1Path }
    }

    Stroke {
        on: root.waves >= 2
        PathSvg { path: Theme.audioWave2Path }
    }

    Stroke {
        on: root.waves >= 3
        PathSvg { path: Theme.audioWave3Path }
    }

    Stroke {
        on: root.slashed
        PathSvg { path: Theme.audioSlashPath }
    }
}
