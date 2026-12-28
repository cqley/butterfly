import qs.core
import qs.motion
import QtQuick

Item {
    id: root
    property real radius: 0
    property real room: 0
    readonly property real tall: Math.max(0, Math.min(Theme.snowH, root.room - 1)) * grow.shaped

    Spring {
        id: grow
        snap: !Cfg.ready
        target: Theme.snow ? 1 : 0
        response: Theme.snowResponse
        damping: 1
        hold: Theme.springHold
        settle: Theme.scaleSettle(Theme.snowH)
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
        Component.onCompleted: land(target)
    }

    Loader {
        y: -Theme.snowBleed
        width: parent.width
        height: Theme.snowBleed + Math.ceil(root.radius) + Theme.snowUnder
        active: root.tall > 0
        sourceComponent: fx
    }

    Component {
        id: fx

        ShaderEffect {
            fragmentShader: Qt.resolvedUrl("snow.qsb")
            property vector2d itemSize: Qt.vector2d(width, height)
            property real bleed: Theme.snowBleed
            property real radius: root.radius
            property real tall: root.tall
            property real under: Theme.glass ? 0 : Theme.snowUnder
            property color face: Theme.snowFace
            property color dusk: Theme.snowDusk
        }
    }
}
