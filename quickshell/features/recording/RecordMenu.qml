import qs.core
import qs.ui
import QtQuick
import Quickshell

Pick {
    id: root
    readonly property var items: Record.items

    n: items.length
    rows: Theme.recordRows
    width: Theme.recordW - 2 * Theme.recordPad
    height: col.height
    focus: shown

    function run() {
        if (n)
            Record.pick(items[sel])
    }

    onVisibleChanged: {
        if (visible)
            forceActiveFocus()
        else
            reset()
    }

    Connections {
        target: Record
        function onOpenChanged() {
            if (!Record.open)
                return
            root.reset()
            root.forceActiveFocus()
        }
        function onItemsChanged() {
            if (root.sel >= root.n)
                root.sel = Math.max(0, root.n - 1)
        }
    }

    Keys.onPressed: e => {
        const k = e.key
        if (k === Qt.Key_Escape)
            Record.open = false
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
            height: Math.min(root.n, Theme.recordRows) * Theme.recordRowH
            clip: true
            visible: root.n > 0

            ScriptModel {
                id: recordModel
                values: root.items
                objectProp: "label"
            }

            Item {
                id: list
                width: parent.width
                height: root.n * Theme.recordRowH
                y: -root.start * Theme.recordRowH

                Behavior on y {
                    NumberAnimation {
                        duration: root.snap ? 0 : root.dur
                        easing.type: Theme.ease
                    }
                }

                Rectangle {
                    x: Theme.selInset
                    y: root.sel * Theme.recordRowH + Theme.selGap / 2
                    width: list.width - Theme.selInset * 2
                    height: Theme.recordRowH - Theme.selGap
                    radius: height / 2
                    color: Theme.selFill
                    border.width: Theme.surfaceBorderWidth
                    border.color: Theme.surfaceBorder
                    antialiasing: true

                    Mark {
                        label: root.items[root.sel] ? root.items[root.sel].label : ""
                        tint: root.items[root.sel] && root.items[root.sel].kind === "stop" ? Theme.red : Theme.accent
                    }

                    Behavior on y {
                        NumberAnimation {
                            duration: root.snap ? 0 : root.dur
                            easing.type: Theme.ease
                        }
                    }
                }

                Repeater {
                    model: recordModel

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool isStop: !!modelData && modelData.kind === "stop"
                        readonly property bool selected: root.sel === row.index

                        y: row.index * Theme.recordRowH
                        width: list.width
                        height: Theme.recordRowH

                        Txt {
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.rowX
                            anchors.right: parent.right
                            anchors.rightMargin: Theme.rowR
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: Theme.rowTextY
                            text: row.modelData ? row.modelData.label : ""
                            elide: Text.ElideRight
                            font.pixelSize: Theme.fsL
                            font.weight: Font.Normal
                            color: row.isStop ? Theme.red : row.selected ? Theme.accent : Theme.fg

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.glide
                                    easing.type: Theme.ease
                                }
                            }
                        }

                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: m => root.aim(mapToItem(null, m.x, m.y), row.index)
                            onClicked: {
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
            height: empty.implicitHeight + Theme.netEmptyPad
            visible: root.n === 0

            Txt {
                id: empty
                anchors.centerIn: parent
                text: "no sources"
                opacity: Theme.dimEmpty
            }
        }
    }
}
