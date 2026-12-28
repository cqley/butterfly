import qs.core
import qs.motion
import QtQuick

Item {
    id: root
    property real radius: 0
    property real restW: 0
    property bool still: false
    property real clock: 0
    readonly property int bulbs: 2 * Math.max(3, Math.min(5, Math.round(root.restW / Theme.lightsSwag)))

    Spring {
        id: lower
        snap: !Cfg.ready
        target: Theme.lights ? 1 : 0
        response: Theme.lightsResponse
        damping: 1
        hold: Theme.springHold
        settle: Theme.scaleSettle(Theme.lightsDrop)
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
        Component.onCompleted: land(target)
    }

    Timer {
        interval: Theme.lightsTick
        repeat: true
        running: lower.shaped > 0 && !root.still
        onTriggered: root.clock = (root.clock + 2 * Math.PI * Theme.lightsTick / Theme.lightsCycle) % (2 * Math.PI)
    }

    Loader {
        id: slot
        readonly property int lip: Math.ceil(root.radius) + Theme.lightsUnder
        y: root.height - lip
        width: parent.width
        height: lip + Theme.lightsDrop + Theme.lightsGlow
        active: lower.shaped > 0
        sourceComponent: fx
    }

    Component {
        id: fx

        ShaderEffect {
            fragmentShader: Qt.resolvedUrl("lights.qsb")
            property vector2d itemSize: Qt.vector2d(width, height)
            property real lip: slot.lip
            property real radius: root.radius
            property real under: Theme.glass ? 0 : Theme.lightsUnder
            property real sag: Theme.lightsSag
            property real lift: (1 - lower.shaped) * (Theme.lightsDrop + Theme.lightsGlow)
            property real glow: Theme.lightsGlow
            property real count: root.bulbs
            property real clock: root.clock
            property color wire: Theme.lightsWire
            property color toneA: Theme.festGold
            property color toneB: Theme.festBerry
            property color toneC: Theme.festSnow
            property color toneD: Theme.festFir
        }
    }
}
