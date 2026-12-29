import qs.core
import qs.motion
import qs.ui
import qs.styles.retro
import QtQuick
import QtQuick.Shapes

Panel {
    id: root
    property var flow: Polkit.flow
    property bool slip: false
    property string heading: ""
    property string detail: ""
    property string hint: ""
    readonly property string failText: "authentication failed, try again"
    property string fault: root.failText
    readonly property bool asking: !!flow && flow.isResponseRequired
    readonly property bool busy: shown && !!flow && !flow.isResponseRequired && !flow.isCompleted
    readonly property bool canSubmit: asking && input.text !== ""
    readonly property bool armed: canSubmit || busy
    readonly property string shacklePath: Theme.authShackleHead + leg.toFixed(2)
    property bool unlocked: false
    property bool working: false
    property real turn: root.slip ? 1 : 0
    property real leg: root.unlocked ? Theme.authLockOpen : Theme.authLockShut

    Behavior on turn { NumberAnimation { duration: Theme.glide; easing.type: Theme.ease } }
    Behavior on leg { NumberAnimation { duration: Theme.authLockGlide; easing.type: Theme.ease } }

    pad: Theme.authPad
    width: Theme.authW - 2 * Theme.authPad
    height: col.height
    focus: shown
    owner: Polkit
    focusTarget: input
    freshOnShow: true
    onFresh: reset()

    onFlowChanged: if (flow) {
        reset()
        take()
    }

    onArmedChanged: hold()
    onBusyChanged: hold()

    function hold() {
        if (!flow || flow.isCompleted)
            return
        unlocked = armed
        working = busy
    }

    function take() {
        if (!flow)
            return
        const p = (flow.inputPrompt || "").trim().replace(/:$/, "").trim().toLowerCase()
        heading = (flow.message || "").toLowerCase()
        detail = flow.actionId || ""
        hint = p === "" ? "password" : p
        if (flow.supplementaryIsError && flow.supplementaryMessage !== "")
            fault = flow.supplementaryMessage.toLowerCase()
    }

    function submit() {
        if (!root.asking || input.text === "") return
        root.flow.submit(input.text)
        input.text = ""
        input.forceActiveFocus()
    }

    function refocus() {
        if (root.visible)
            input.forceActiveFocus()
    }

    function cancel() {
        Polkit.cancel()
    }

    function reset() {
        shake.stop()
        field.x = 0
        input.text = ""
        slip = false
        unlocked = false
        working = false
        fault = root.failText
    }

    Connections {
        target: Polkit.flow
        function onInputPromptChanged() { root.take() }
        function onIsResponseRequiredChanged() {
            if (!root.asking)
                return
            input.text = ""
            Qt.callLater(root.refocus)
        }
        function onAuthenticationFailed() {
            root.take()
            root.slip = true
            shake.restart()
            Qt.callLater(root.refocus)
        }
        function onSupplementaryMessageChanged() {
            root.take()
            if (Polkit.flow && Polkit.flow.supplementaryIsError && Polkit.flow.supplementaryMessage !== "")
                root.slip = true
        }
    }

    Keys.onPressed: e => Binds.run(e, { cancel: () => root.cancel() })

    SequentialAnimation {
        id: shake

        NumberAnimation {
            target: field
            property: "x"
            to: Theme.authShake
            duration: Theme.authShakeStep
            easing.type: Easing.OutSine
        }

        SequentialAnimation {
            loops: 2

            NumberAnimation {
                target: field
                property: "x"
                to: -Theme.authShake
                duration: Theme.authShakeStep * 2
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                target: field
                property: "x"
                to: Theme.authShake
                duration: Theme.authShakeStep * 2
                easing.type: Easing.InOutSine
            }
        }

        NumberAnimation {
            target: field
            property: "x"
            to: 0
            duration: Theme.authShakeStep
            easing.type: Easing.InSine
        }
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.authSpacing

        Item {
            width: parent.width
            height: Math.max(Theme.authIcon, head.height)

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.authIcon
                height: Theme.authIcon
                radius: Theme.authIconR
                color: Theme.chip
                border.width: Theme.surfaceBorderWidth
                border.color: Theme.surfaceBorder
                antialiasing: true

                Shape {
                    anchors.centerIn: parent
                    width: Theme.iconGrid
                    height: Theme.iconGrid
                    scale: Theme.authGlyph / Theme.iconGrid
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeWidth: Theme.iconStroke
                        strokeColor: Theme.fg
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: Theme.lockGlyphPath }
                    }
                }
            }

            Column {
                id: head
                x: Theme.authIcon + Theme.authHeadGap
                width: parent.width - x
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.authHeadTextGap

                Txt {
                    width: parent.width
                    height: Theme.authTitleH
                    verticalAlignment: Text.AlignVCenter
                    text: Lang.say("authentication required")
                    font.pixelSize: Theme.fsL
                    font.weight: Font.DemiBold
                }

                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: root.heading
                    wrapMode: Text.Wrap
                    maximumLineCount: Theme.authMsgLines
                    elide: Text.ElideRight
                    opacity: Theme.dimMuted
                    font.pixelSize: Theme.fsS
                }
            }
        }

        Item {
            width: parent.width
            height: Theme.authFieldH + Theme.authStatusGap + Theme.authStatusH

            Rectangle {
                id: field
                width: parent.width
                height: Theme.authFieldH
                radius: Theme.authFieldR
                color: Theme.field
                border.width: Theme.surfaceBorderWidth
                border.color: root.slip ? Theme.red : input.activeFocus ? Theme.accent : Theme.surfaceBorder
                antialiasing: true

                Behavior on border.color { ColorAnimation { duration: Theme.feedbackDuration } }

                Edge {
                    visible: !root.slip && !input.activeFocus
                    sunk: true
                }

                TextInput {
                    id: input
                    x: Theme.authFieldTextX
                    width: parent.width - 2 * Theme.authFieldTextX - dots.width
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.bg
                    echoMode: root.flow && root.flow.responseVisible ? TextInput.Normal : TextInput.Password
                    passwordCharacter: Theme.passChar
                    selectByMouse: true
                    clip: true
                    font.family: Theme.font
                    transform: Translate {
                        y: Math.round(Theme.retroTextK * input.font.pixelSize)
                    }
                    font.pixelSize: Theme.fsL
                    font.weight: Font.Medium
                    readOnly: !root.asking
                    cursorVisible: root.asking && activeFocus
                    onTextEdited: root.slip = false
                    onAccepted: root.submit()
                }

                Txt {
                    x: input.x
                    width: input.width
                    anchors.verticalCenter: parent.verticalCenter
                    text: Lang.say(root.hint)
                    visible: input.text === "" && !root.working
                    elide: Text.ElideRight
                    opacity: Theme.dimHint
                    font.pixelSize: Theme.fsL
                }

                Row {
                    id: dots
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.authFieldTextX
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.authDotGap
                    opacity: root.working ? 1 : 0

                    Behavior on opacity { NumberAnimation { duration: Theme.fade; easing.type: Theme.ease } }

                    Repeater {
                        model: Theme.authDots

                        Rectangle {
                            required property int index
                            width: Theme.authDotS
                            height: Theme.authDotS
                            radius: width / 2
                            color: Theme.fg
                            opacity: Theme.dimHint
                            antialiasing: true

                            SequentialAnimation on opacity {
                                running: root.working
                                loops: Animation.Infinite

                                PauseAnimation { duration: index * Theme.authDotStagger }

                                NumberAnimation {
                                    to: 1
                                    duration: Theme.authDotStep
                                    easing.type: Easing.InOutSine
                                }

                                NumberAnimation {
                                    to: Theme.dimHint
                                    duration: Theme.authDotStep
                                    easing.type: Easing.InOutSine
                                }

                                PauseAnimation { duration: (Theme.authDots - 1 - index) * Theme.authDotStagger }
                            }
                        }
                    }
                }
            }

            Txt {
                y: Theme.authFieldH + Theme.authStatusGap
                width: parent.width
                height: Theme.authStatusH
                verticalAlignment: Text.AlignVCenter
                text: root.detail
                opacity: Theme.dimGhost * Math.max(0, 1 - 2 * root.turn)
                elide: Text.ElideMiddle
                font.pixelSize: Theme.fsXS
            }

            Txt {
                y: Theme.authFieldH + Theme.authStatusGap
                width: parent.width
                height: Theme.authStatusH
                verticalAlignment: Text.AlignVCenter
                text: Lang.say(root.fault)
                color: Theme.redInk
                opacity: Math.max(0, 2 * root.turn - 1)
                elide: Text.ElideRight
                font.pixelSize: Theme.fsXS
            }
        }

        Item {
            width: parent.width
            height: Theme.authBtnH

            Row {
                anchors.right: parent.right
                spacing: Theme.authBtnGap

                Rectangle {
                    width: Theme.authBtnH
                    height: Theme.authBtnH
                    radius: Theme.corner(height / 2)
                    property real lit: cancelArea.containsMouse ? 1 : 0
                    color: Theme.blend(Theme.chip, Theme.tile, lit)
                    scale: cancelScale.shaped
                    antialiasing: true
                    transformOrigin: Item.Center

                    ScaleSpring {
                        id: cancelScale
                        size: Theme.authBtnH
                        target: cancelArea.pressed ? Theme.feedbackPressScale : cancelArea.containsMouse ? Theme.feedbackHoverScale : 1
                    }

                    Edge { sunk: cancelArea.pressed }

                    Behavior on lit { NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease } }

                    Shape {
                        anchors.centerIn: parent
                        width: Theme.iconGrid
                        height: Theme.iconGrid
                        scale: Theme.authGlyph / Theme.iconGrid
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeWidth: Theme.iconStroke
                            strokeColor: cancelArea.containsMouse ? Theme.redSoft : Theme.fg
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: Theme.authCrossPath }

                            Behavior on strokeColor { ColorAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease } }
                        }
                    }

                    MouseArea {
                        id: cancelArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.cancel()
                    }
                }

                Rectangle {
                    readonly property bool live: root.unlocked && !root.working
                    width: Theme.authBtnH
                    height: Theme.authBtnH
                    radius: Theme.corner(height / 2)
                    color: Theme.accent
                    opacity: live ? (okArea.pressed ? Theme.authPressed : 1) : Theme.authDisabled
                    scale: okScale.shaped
                    antialiasing: true
                    transformOrigin: Item.Center

                    Edge { sunk: okArea.pressed }

                    ScaleSpring {
                        id: okScale
                        size: Theme.authBtnH
                        target: parent.live && okArea.pressed ? Theme.feedbackPressScale : parent.live && okArea.containsMouse ? Theme.feedbackHoverScale : 1
                    }

                    Behavior on opacity { NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease } }

                    Shape {
                        anchors.centerIn: parent
                        width: Theme.iconGrid
                        height: Theme.iconGrid
                        scale: Theme.authGlyph / Theme.iconGrid
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeWidth: Theme.iconStroke
                            strokeColor: Theme.bg
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: Theme.authBodyPath }
                        }

                        ShapePath {
                            strokeWidth: Theme.iconStroke
                            strokeColor: Theme.bg
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            PathSvg { path: root.shacklePath }
                        }
                    }

                    MouseArea {
                        id: okArea
                        anchors.fill: parent
                        enabled: root.canSubmit
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.submit()
                    }
                }
            }
        }
    }
}
