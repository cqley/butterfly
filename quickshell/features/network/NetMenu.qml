import qs.core
import qs.ui
import QtQuick
import Quickshell

Pick {
    id: root
    readonly property var items: Net.list
    readonly property bool ask: Net.asking !== ""

    n: items ? items.length : 0
    rows: Theme.netRows
    width: Theme.netW - 2 * Theme.netPad
    height: col.height
    focus: shown

    property string selSsid: ""
    readonly property string selKey: items && items[sel] ? String(items[sel].ssid) : ""

    function fresh() {
        reset()
        selSsid = ""
        pass.text = ""
    }

    function remember() {
        if (items && items[sel])
            selSsid = items[sel].ssid
    }

    function syncSel() {
        if (!n) {
            selSsid = ""
            return
        }
        if (selSsid !== "") {
            for (let i = 0; i < n; i++) {
                if (items[i] && items[i].ssid === selSsid) {
                    if (i !== sel) {
                        hold()
                        sel = i
                    }
                    return
                }
            }
        }
        const i = Math.max(0, Math.min(n - 1, sel))
        if (i !== sel) {
            hold()
            sel = i
        }
        remember()
    }

    function run() {
        if (ask) {
            Net.submitPsk(pass.text)
            return
        }
        if (n && !Net.busy)
            Net.pick(items[sel])
    }

    function statusOf(item) {
        if (!item)
            return ""
        if (Net.pending === item.ssid && Net.phase !== "")
            return Net.phase
        return ""
    }

    onVisibleChanged: {
        if (visible)
            forceActiveFocus()
        else
            fresh()
    }

    onAskChanged: {
        if (ask) {
            pass.text = ""
            pass.forceActiveFocus()
        } else if (visible) {
            forceActiveFocus()
        }
    }

    Connections {
        target: Net
        function onOpenChanged() {
            if (!Net.open)
                return
            root.fresh()
            root.forceActiveFocus()
        }
        function onListChanged() { root.syncSel() }
    }

    Connections {
        target: root
        function onSelChanged() { root.remember() }
    }

    Keys.onPressed: e => {
        const k = e.key
        if (k === Qt.Key_Escape) {
            if (ask || (Net.busy && Net.phase === "connecting"))
                Net.cancelAsk()
            else
                Net.open = false
        } else if (ask)
            return
        else if (k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space)
            run()
        else if (!nav(e))
            return
        e.accepted = true
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.listGap

        Item {
            width: parent.width
            height: Theme.netRowH

            Txt {
                anchors.left: parent.left
                anchors.leftMargin: Theme.netTitleX
                anchors.verticalCenter: parent.verticalCenter
                text: Net.title
                font.weight: Font.DemiBold
                color: Net.phase !== "" ? Theme.accent : !Net.available || !Net.enabled ? Theme.red : Theme.fg
                opacity: pulse.running ? Theme.dimMuted + (1 - Theme.dimMuted) * pulse.val : 1


                Behavior on color {
                    ColorAnimation {
                        duration: Theme.glide
                        easing.type: Theme.ease
                    }
                }
            }

            QtObject {
                id: pulse
                property real val: 1
                property bool running: Net.phase === "connecting" || Net.phase === "disconnecting"
            }

            SequentialAnimation {
                running: pulse.running
                loops: Animation.Infinite

                NumberAnimation {
                    target: pulse
                    property: "val"
                    from: 1
                    to: 0
                    duration: Theme.blink
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    target: pulse
                    property: "val"
                    from: 0
                    to: 1
                    duration: Theme.blink
                    easing.type: Easing.InOutSine
                }
            }

            Rectangle {
                id: toggle
                readonly property real gap: (height - Theme.netKnob) / 2
                anchors.right: parent.right
                anchors.rightMargin: Theme.netToggleInset
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.netToggleW
                height: Theme.netToggleH
                radius: height / 2
                color: Net.enabled ? Theme.accent : Theme.tile
                opacity: !Net.available || Net.busy || Net.toggling ? Theme.dimMid : 1
                transformOrigin: Item.Center
                scale: toggleArea.pressed ? Theme.feedbackPressScale : toggleArea.containsMouse ? Theme.feedbackHoverScale : 1
                antialiasing: true

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.glide
                        easing.type: Theme.ease
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.glide
                        easing.type: Theme.ease
                    }
                }

                Rectangle {
                    x: Net.enabled ? toggle.width - width - toggle.gap : toggle.gap
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.netKnob
                    height: Theme.netKnob
                    radius: width / 2
                    color: Theme.fg
                    antialiasing: true

                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.glide
                            easing.type: Theme.ease
                        }
                    }
                }

                MouseArea {
                    id: toggleArea
                    anchors.fill: parent
                    enabled: Net.available && !Net.busy && !Net.toggling
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Net.toggleWifi()
                }
            }
        }

        Item {
            width: parent.width
            height: Math.min(root.n, Theme.netRows) * Theme.netRowH
            clip: true
            visible: Net.available && Net.enabled && root.n > 0

            ScriptModel {
                id: netModel
                values: root.items
                objectProp: "ssid"
            }

            Item {
                id: list
                width: parent.width
                height: root.n * Theme.netRowH
                y: -root.start * Theme.netRowH

                Behavior on y {
                    NumberAnimation {
                        duration: root.snap ? 0 : root.dur
                        easing.type: Theme.ease
                    }
                }

                Rectangle {
                    x: Theme.selInset
                    y: root.sel * Theme.netRowH + Theme.selGap / 2
                    width: list.width - Theme.selInset * 2
                    height: Theme.netRowH - Theme.selGap
                    radius: height / 2
                    color: Theme.selFill
                    border.width: Theme.surfaceBorderWidth
                    border.color: Theme.surfaceBorder
                    antialiasing: true
                    visible: !root.ask

                    Mark {
                        label: root.items && root.items[root.sel] ? root.items[root.sel].ssid : ""
                    }

                    Behavior on y {
                        NumberAnimation {
                            duration: root.snap ? 0 : root.dur
                            easing.type: Theme.ease
                        }
                    }
                }

                Repeater {
                    model: netModel

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool on: !!modelData && !!modelData.active
                        readonly property bool aimed: !!modelData && Net.pending === modelData.ssid
                        readonly property bool busy: aimed && Net.phase !== ""
                        readonly property string status: root.statusOf(modelData)
                        readonly property real sig: modelData ? modelData.signal : 0
                        readonly property bool locked: !!modelData && !!modelData.locked
                        readonly property bool selected: !root.ask && root.selKey !== "" && !!modelData && root.selKey === modelData.ssid
                        readonly property bool onscreen: row.index >= root.start && row.index < root.start + root.rows

                        y: row.index * Theme.netRowH
                        width: list.width
                        height: Theme.netRowH
                        opacity: root.ask && Net.asking !== (modelData ? modelData.ssid : "") ? Theme.dimHint : 1

                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.glide
                                easing.type: Theme.ease
                            }
                        }

                        Txt {
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.rowX
                            anchors.right: meta.left
                            anchors.rightMargin: Theme.rowGap
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: Theme.rowTextY
                            text: row.modelData ? row.modelData.ssid : ""
                            elide: Text.ElideRight
                            font.pixelSize: Theme.fsL
                            font.weight: row.on || row.aimed ? Font.DemiBold : Font.Normal
                            color: row.on || row.aimed || row.selected ? Theme.accent : Theme.fg

                            Behavior on color {
                                ColorAnimation {
                                    duration: root.snap ? 0 : Theme.glide
                                    easing.type: Theme.ease
                                }
                            }
                        }

                        Row {
                            id: meta
                            anchors.right: parent.right
                            anchors.rightMargin: Theme.netMetaR
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Theme.rowGap

                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.status
                                font.pixelSize: Theme.fsS
                                color: Theme.accent
                                opacity: row.busy ? Theme.dimMid + (1 - Theme.dimMid) * pulse.val : 0
                                visible: text !== ""
                            }

                            Lock {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: row.locked && !row.on && row.status === ""
                                opacity: Theme.dimMuted
                            }

                            Sig {
                                anchors.verticalCenter: parent.verticalCenter
                                level: Math.round(row.sig * Theme.sigBars)
                                tint: row.on || row.aimed ? Theme.accent : Theme.fg
                                opacity: row.busy ? Theme.dimHint : 1

                                Behavior on tint {
                                    ColorAnimation {
                                        duration: Theme.glide
                                        easing.type: Theme.ease
                                    }
                                }

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: Theme.glide
                                        easing.type: Theme.ease
                                    }
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: row.onscreen
                            hoverEnabled: row.onscreen
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: m => {
                                if (!root.ask)
                                    root.aim(mapToItem(null, m.x, m.y), row.index)
                            }
                            onClicked: {
                                if (root.ask)
                                    Net.cancelAsk()
                                root.sel = row.index
                                root.run()
                            }
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: empty.implicitHeight + Theme.emptyPad
            visible: Net.available && Net.enabled && root.n === 0

            Txt {
                id: empty
                anchors.centerIn: parent
                text: "no networks"
                opacity: Theme.dimEmpty
            }
        }

        Column {
            width: parent.width
            spacing: Theme.listGap
            visible: root.ask

            Rectangle {
                width: parent.width
                height: Theme.netFieldH
                radius: height / 2
                color: Theme.chip
                border.color: Theme.accent
                border.width: pass.activeFocus ? Theme.feedbackFocusBorder : 0
                antialiasing: true

                Behavior on border.width { NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease } }

                TextInput {
                    id: pass
                    anchors.fill: parent
                    anchors.leftMargin: Theme.rowR
                    anchors.rightMargin: Theme.rowR
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.fg
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.bg
                    echoMode: TextInput.Password
                    passwordCharacter: Theme.passChar
                    selectByMouse: true
                    font.family: Theme.font
                    font.pixelSize: Theme.fsL
                    clip: true

                    Keys.onPressed: e => {
                        const k = e.key
                        if (k === Qt.Key_Escape) {
                            Net.cancelAsk()
                            root.forceActiveFocus()
                            e.accepted = true
                        } else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
                            root.run()
                            e.accepted = true
                        }
                    }
                }

                Txt {
                    anchors.left: parent.left
                    anchors.leftMargin: Theme.rowR
                    anchors.verticalCenter: parent.verticalCenter
                    text: "password"
                    opacity: Theme.dimHint
                    font.pixelSize: Theme.fsL
                    visible: pass.text === ""
                }
            }
        }

        Item {
            width: parent.width
            height: err.implicitHeight
            visible: Net.error !== ""

            Txt {
                id: err
                anchors.horizontalCenter: parent.horizontalCenter
                text: Net.error
                color: Theme.red
                font.pixelSize: Theme.fsS
            }
        }
    }
}
