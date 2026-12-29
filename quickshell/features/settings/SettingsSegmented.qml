import qs.core
import qs.motion
import qs.ui
import qs.styles.retro
import QtQuick

Rectangle {
    id: root
    property var options: []
    property int current: 0
    signal picked(int index)

    readonly property int n: options.length
    readonly property real segW: n ? width / n : 0

    function step(d) {
        if (root.n <= 0)
            return
        root.picked(((root.current + d) % root.n + root.n) % root.n)
    }

    width: Theme.settingsSegW
    height: Theme.settingsSegH
    radius: Theme.settingsSegRadius
    color: Theme.settingsSegBg
    antialiasing: true
    activeFocusOnTab: true

    Keys.onPressed: e => {
        Settings.keyNav = true
        Binds.run(e, {
            left: () => root.step(-1),
            right: () => root.step(1)
        }, "hold")
    }

    Edge { sunk: true }

    SettingsFocus {
        radius: root.radius + Theme.corner(Theme.settingsFocusPad)
        focused: root.activeFocus
    }

    Spring {
        id: thumb
        target: root.current
        response: Theme.settingsMoveResponse
        damping: Theme.settingsMoveDamping
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
    }

    Rectangle {
        x: root.segW * thumb.value + Theme.retroCut
        y: Theme.retroCut
        width: root.segW - 2 * Theme.retroCut
        height: parent.height - 2 * Theme.retroCut
        radius: parent.radius
        color: Theme.retro ? Theme.retroKey : Theme.settingsTrack
        antialiasing: true

        Edge {}
    }

    Row {
        anchors.fill: parent

        Repeater {
            model: root.options

            Item {
                id: seg
                required property string modelData
                required property int index

                width: root.segW
                height: root.height

                Txt {
                    anchors.centerIn: parent
                    width: parent.width - Theme.settingsSegPadX
                    text: Lang.say(seg.modelData)
                    font.pixelSize: Theme.settingsLabelPx
                    font.weight: root.current === seg.index ? Font.DemiBold : Font.Normal
                    color: Theme.settingsInk
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Settings.keyNav = false
                        root.forceActiveFocus()
                        root.picked(seg.index)
                    }
                }
            }
        }
    }
}
