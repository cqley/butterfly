import qs.core
import qs.motion
import qs.ui
import qs.features.audio
import qs.features.workspaces
import QtQuick

Panel {
    id: root
    property real pillW: width
    property real ear: 0
    readonly property real room: root.pillW - 2 * Theme.osdInset
    readonly property real lead: pos.shaped * (root.room + 2 * root.ear)
    readonly property alias tone: fill.color
    property string kind: "volume"
    readonly property bool volume: root.kind === "volume"
    readonly property bool mic: root.kind === "mic"
    readonly property bool caps: root.kind === "caps"
    readonly property bool workspace: root.kind === "workspace"
    readonly property bool toggle: root.mic || root.caps
    readonly property bool gauge: root.volume || root.kind === "brightness"
    readonly property bool capsOn: Caps.on
    readonly property bool found: root.volume ? Audio.outReady : !root.mic || Audio.inReady
    readonly property bool muted: root.volume && Audio.outMuted || root.mic && Audio.inMuted
    readonly property real level: root.volume ? Audio.outLevel
        : root.mic ? (Audio.inReady && !Audio.inMuted ? 1 : 0)
        : root.caps ? (root.capsOn ? 1 : 0)
        : root.workspace ? 0
        : Osd.bright
    readonly property int waveTier: !root.volume || root.muted || root.level <= 0 ? 0
        : root.level < Theme.audioWaveLowAt ? 1
        : root.level < Theme.audioWaveHighAt ? 2
        : 3
    readonly property bool snap: !root.visible || swap.running
    property real said: root.level > 0 ? 1 : 0
    property real lit: root.muted ? Theme.dimSoft : 1
    readonly property color ink: Theme.mix(Theme.bg, Theme.fg, root.lit)

    Behavior on lit {
        enabled: root.visible && !swap.running
        NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
    }

    Behavior on said {
        NumberAnimation { duration: root.snap ? 0 : Theme.glide; easing.type: Theme.ease }
    }

    Component.onCompleted: root.kind = Osd.kind

    Connections {
        target: Osd
        function onKindChanged() {
            if (root.visible)
                swap.restart()
            else
                root.kind = Osd.kind
        }
    }

    SequentialAnimation {
        id: swap
        NumberAnimation { target: face; property: "opacity"; to: 0; duration: Theme.fall; easing.type: Theme.ease }
        ScriptAction { script: root.kind = Osd.kind }
        NumberAnimation { target: face; property: "opacity"; to: 1; duration: Theme.glide; easing.type: Theme.ease }
    }

    width: root.workspace && !Theme.wide ? Math.max(Theme.w, Workspaces.span + 2 * Theme.osdPad) : Theme.osdW
    height: Theme.h

    Spring {
        id: pos
        snap: !root.visible
        target: root.level
        hold: Theme.osdHold
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
    }

    Rectangle {
        id: fill
        x: Theme.osdInset - root.x
        y: Theme.osdInset
        width: Math.max(0, Math.min(root.room, root.lead - root.ear))
        height: root.height - 2 * Theme.osdInset
        antialiasing: true
        color: root.volume && root.muted ? Theme.osdMuted : root.kind === "brightness" ? Theme.osdLight : Theme.osdFill

        Behavior on color {
            enabled: root.visible
            ColorAnimation { duration: Theme.glide; easing.type: Theme.ease }
        }
    }

    Item {
        id: face
        anchors.fill: parent

        Loader {
            x: Theme.mid(root.width, width)
            active: Theme.wsOsd
            sourceComponent: WsModule { live: root.workspace && root.visible }
        }

        OsdGlyph {
            visible: !root.workspace
            x: Theme.osdPad
            y: Theme.mid(root.height, Theme.osdIcon)
            path: root.volume ? Theme.audioSpeakerPath
                : root.mic ? Theme.audioInPath
                : root.caps ? Theme.osdCapsPath
                : Theme.brightSunPath
            cradle: root.mic ? Theme.audioInCradlePath : ""
            filled: root.mic
            waves: root.waveTier
            slashed: root.muted
            ink: root.ink
            snap: root.snap
        }

        Txt {
            x: Theme.osdPad + Theme.osdIcon + Theme.osdGap
            height: root.height
            verticalAlignment: Text.AlignVCenter
            visible: root.toggle
            text: Lang.say(root.mic ? "microphone" : "caps lock")
            color: root.ink
            font.pixelSize: Theme.fsS
        }

        Txt {
            x: root.width - Theme.osdPad - width
            height: root.height
            verticalAlignment: Text.AlignVCenter
            visible: root.toggle
            opacity: Math.max(0, 1 - 2 * root.said)
            text: Lang.say(root.found ? "off" : "--")
            color: root.ink
            font.pixelSize: Theme.fsS
        }

        Txt {
            x: root.width - Theme.osdPad - width
            height: root.height
            verticalAlignment: Text.AlignVCenter
            visible: root.toggle
            opacity: Math.max(0, 2 * root.said - 1)
            text: Lang.say("on")
            color: root.ink
            font.pixelSize: Theme.fsS
        }

        InkTxt {
            x: root.width - Theme.osdPad - width
            height: root.height
            visible: root.gauge
            text: root.found ? Math.round(root.level * 100) + "%" : "--"
            color: root.ink
            font.pixelSize: Theme.fsS
            font.features: Theme.tabular
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
        onWheel: w => w.accepted = true
    }
}
