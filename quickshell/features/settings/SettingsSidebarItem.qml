import qs.core
import qs.motion
import qs.ui
import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property bool selected: false
    property string icon: ""
    property string label: ""
    signal activated
    signal stepped(int delta)

    width: parent ? parent.width : 0
    height: Theme.settingsSidebarItemH
    activeFocusOnTab: true

    Keys.onPressed: e => {
        Settings.keyNav = true
        Binds.run(e, Object.assign(Binds.step(d => root.stepped(d)), {
            accept: () => root.activated()
        }))
    }

    MouseArea {
        id: touch
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            Settings.keyNav = false
            root.forceActiveFocus()
            root.activated()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.settingsSidebarItemRadius
        color: Theme.settingsRowHover
        border.width: Theme.surfaceBorderWidth
        border.color: Theme.surfaceBorder
        opacity: touch.containsMouse && !root.selected ? 1 : 0
        antialiasing: true

        Behavior on opacity {
            NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease }
        }
    }

    Rectangle {
        id: iconBg
        x: Theme.settingsSidebarPadX
        y: Theme.mid(root.height, height)
        width: Theme.settingsSidebarIconD
        height: Theme.settingsSidebarIconD
        radius: Theme.corner(width / 2)
        property real lit: root.selected ? 1 : 0
        color: Theme.blend(Theme.settingsIconOffBg, Theme.settingsIconOnBg, lit)
        scale: iconScale.shaped
        antialiasing: true

        Behavior on lit {
            NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease }
        }

        ScaleSpring {
            id: iconScale
            size: Theme.settingsSidebarIconD
            target: touch.pressed ? Theme.feedbackPressScale : (touch.containsMouse ? Theme.feedbackHoverScale : 1)
        }

        Shape {
            anchors.centerIn: parent
            width: Theme.iconGrid
            height: Theme.iconGrid
            scale: Theme.settingsSidebarIcon / Theme.iconGrid
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: Theme.glyphStroke(Theme.settingsSidebarIcon, Theme.settingsIconStroke)
                strokeColor: root.selected ? Theme.settingsIconOnInk : Theme.settingsIconOffInk
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: root.icon }
            }
        }
    }

    Txt {
        anchors.left: iconBg.right
        anchors.leftMargin: Theme.settingsSidebarPadX
        anchors.verticalCenter: parent.verticalCenter
        text: Lang.say(root.label)
        font.pixelSize: Theme.settingsSidebarPx
        color: Theme.settingsInk
    }
}
