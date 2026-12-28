import qs.core
import qs.motion
import qs.features.workspaces
import QtQuick
import QtQuick.Effects

Item {
    id: root
    readonly property int letters: 26
    readonly property int current: Workspaces.current
    property int last: Workspaces.current
    readonly property int base: Math.floor(spin.shaped)
    readonly property real frac: spin.shaped - root.base

    implicitWidth: (2 * Theme.wideReach + 1) * Theme.widePitch

    function wrap(n) {
        return ((n % root.letters) + root.letters) % root.letters
    }

    onCurrentChanged: {
        let d = root.wrap(root.current - root.last)
        if (d > root.letters / 2)
            d -= root.letters
        root.last = root.current
        if (!Workspaces.synced) {
            spin.target = root.current - 1
            spin.land(spin.target)
            return
        }
        spin.target += d
    }

    Spring {
        id: spin
        response: Theme.wsResponse
        damping: 1
        hold: Theme.springHold
        settle: Theme.scaleSettle(Theme.widePitch)
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
        Component.onCompleted: {
            target = root.current - 1
            land(target)
        }
    }

    Loader {
        active: Theme.ornaments
        x: (root.width - Theme.wheelGlowS) / 2
        y: (root.height - Theme.wheelGlowS) / 2 + Theme.wideOffsetY
        width: Theme.wheelGlowS
        height: Theme.wheelGlowS
        sourceComponent: RectangularShadow {
            radius: width / 2
            blur: Theme.wheelGlow
            color: Qt.rgba(Theme.festGold.r, Theme.festGold.g, Theme.festGold.b, Theme.wheelGlowInk)
        }
    }

    Repeater {
        model: 2 * Theme.wideReach + 3

        Text {
            required property int index
            readonly property int slot: index - Theme.wideReach - 1
            readonly property real d: Math.abs(slot - root.frac)
            readonly property real near: Math.max(0, 1 - d)
            readonly property real fade: Math.max(0, 1 - d / (Theme.wideReach + 0.5))

            x: root.width / 2 + (slot - root.frac) * Theme.widePitch - width / 2
            y: Theme.wideOffsetY
            width: Theme.widePitch
            height: root.height
            text: String.fromCharCode(97 + root.wrap(root.base + slot))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: Theme.mix(Theme.bg, Theme.ornaments ? Theme.mix(Theme.fg, Theme.festInk, near) : Theme.fg, Theme.wideDim + (1 - Theme.wideDim) * near)
            opacity: Math.min(1, fade * 2)
            visible: opacity > 0
            font.family: Theme.wideFont
            font.pixelSize: Theme.widePx
            renderType: Text.QtRendering
            textFormat: Text.PlainText
        }
    }
}
