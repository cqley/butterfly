import qs.core
import qs.motion
import qs.styles.retro
import QtQuick
import QtQuick.Shapes

Rectangle {
    id: root
    property bool checked: false
    signal toggled(bool checked)

    readonly property real gap: (height - Theme.settingsToggleKnob) / 2
    property real lit: root.checked ? 1 : 0

    function rowActivate() {
        root.toggled(!root.checked)
    }

    width: Theme.settingsToggleW
    height: Theme.settingsToggleH
    radius: Theme.corner(height / 2)
    color: Theme.retro ? Theme.retroWell : Theme.blend(Theme.settingsTrack, Theme.accent, root.lit)
    antialiasing: true
    activeFocusOnTab: true

    Keys.onPressed: e => {
        Settings.keyNav = true
        Binds.run(e, {
            accept: () => root.toggled(!root.checked),
            left: root.checked ? () => root.toggled(false) : null,
            right: root.checked ? null : () => root.toggled(true)
        })
    }

    Behavior on lit {
        NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
    }

    SettingsFocus {
        radius: root.radius + Theme.corner(Theme.settingsFocusPad)
        focused: root.activeFocus
    }

    Spring {
        id: knob
        target: root.checked ? 1 : 0
        response: Theme.settingsMoveResponse
        damping: Theme.settingsMoveDamping
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
    }

    Edge { sunk: true }

    Shape {
        anchors.centerIn: parent
        width: Theme.iconGrid
        height: Theme.iconGrid
        scale: Theme.settingsCheck / Theme.iconGrid
        visible: Theme.retro
        opacity: root.lit
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: Theme.glyphStroke(Theme.settingsCheck, Theme.settingsCheckStroke)
            strokeColor: Theme.accent
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            PathSvg { path: Theme.retroCheckPath }
        }
    }

    Rectangle {
        visible: !Theme.retro
        x: root.gap + knob.value * (root.width - width - 2 * root.gap)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.settingsToggleKnob
        height: Theme.settingsToggleKnob
        radius: Theme.corner(width / 2)
        color: root.checked && (Theme.paper || !Theme.whiteKnobs) ? Theme.settingsBg : Theme.knobInk
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Theme.glide; easing.type: Theme.ease }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: Theme.retro ? -Theme.settingsSliderHitPad : 0
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Settings.keyNav = false
            root.forceActiveFocus()
            root.toggled(!root.checked)
        }
    }
}
