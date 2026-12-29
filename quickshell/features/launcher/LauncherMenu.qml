import qs.core
import qs.ui
import qs.styles.retro
import QtQuick
import Quickshell

Pick {
    id: root
    readonly property var raw: Launcher.find(input.text)
    property var results: raw
    readonly property string selId: view[sel] ? view[sel].id : ""
    view: results

    n: view.length
    rows: Theme.rows
    pad: Theme.lpad
    width: Theme.launchW - 2 * Theme.lpad
    height: col.height
    owner: Theme.wide ? null : Launcher
    focusTarget: input
    onFresh: clear()

    readonly property var icons: Object.create(null)

    function iconFor(name) {
        if (!(name in icons))
            icons[name] = src(name)
        return icons[name]
    }

    function src(icon) {
        const value = String(icon || "")
        if (value === "")
            return ""
        return value.startsWith("/") || value.indexOf("://") >= 0 ? Theme.url(value) : Quickshell.iconPath(value, true)
    }

    function clear() {
        reset()
        input.text = ""
    }

    Timer {
        id: swap
        interval: Theme.fade
        onTriggered: {
            root.hold()
            root.view = root.results
            root.churn = false
        }
    }

    onRawChanged: {
        const r = results || []
        const key = a => [a && a.id, a && a.name, a && a.comment, a && a.genericName, a && a.iconName].map(String).join("\u0000")
        const changed = raw.length !== r.length || raw.some((a, i) => key(a) !== key(r[i]))
        if (!changed) return
        results = raw
        sel = 0
    }

    onResultsChanged: {
        if (!shown) {
            view = results
            return
        }
        const sameSize = Math.min(results.length, Theme.rows) === Math.min(view.length, Theme.rows)
        if (sameSize) {
            root.hold()
            view = results
            return
        }
        churn = true
        swap.restart()
    }

    Column {
        id: col
        width: parent.width
        spacing: Theme.listGap

        Item {
            width: parent.width
            height: Theme.searchH

            Rectangle {
                anchors.fill: parent
                radius: Theme.corner(height / 2)
                color: Theme.field
                opacity: Theme.retro ? 1 : input.activeFocus ? Theme.launchSearchFocusOpacity : Theme.launchSearchOpacity
                antialiasing: true

                Behavior on opacity { NumberAnimation { duration: Theme.feedbackDuration; easing.type: Theme.ease } }

                Edge { sunk: true }
            }

            Item {
                x: Theme.launchSearchIconX
                width: Theme.launchSearchIconBox
                height: Theme.launchSearchIconBox
                anchors.verticalCenter: parent.verticalCenter
                opacity: Theme.launchSearchIconOpacity

                Rectangle {
                    x: Theme.launchSearchLensInset
                    y: Theme.launchSearchLensInset
                    width: Theme.launchSearchLensSize
                    height: Theme.launchSearchLensSize
                    radius: width / 2
                    color: "transparent"
                    border.width: Theme.launchSearchIconBorder
                    border.color: Theme.fg
                    antialiasing: true
                }

                Rectangle {
                    x: Theme.launchSearchHandleX
                    y: Theme.launchSearchHandleY
                    width: Theme.launchSearchHandleW
                    height: Theme.launchSearchHandleH
                    radius: height / 2
                    rotation: Theme.launchSearchHandleRot
                    transformOrigin: Item.Left
                    color: Theme.fg
                    antialiasing: true
                }
            }

            TextInput {
                id: input
                x: Theme.launchSearchTextX
                width: parent.width - Theme.launchSearchTextX - Theme.launchSearchTextRight
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.fg
                selectionColor: Theme.accent
                selectedTextColor: Theme.bg
                selectByMouse: true
                font.family: Theme.font
                transform: Translate {
                    y: Math.round(Theme.retroTextK * input.font.pixelSize)
                }
                font.pixelSize: Theme.fsL
                font.weight: Font.Medium
                clip: true

                Keys.onPressed: e => Binds.run(e, Object.assign(Binds.list((d, w) => root.move(d, w), () => root.n), {
                    left: null,
                    right: null,
                    cancel: () => Launcher.open = false,
                    accept: () => Launcher.run(root.view[root.sel])
                }), "insert")
            }

            Txt {
                x: input.x
                anchors.verticalCenter: parent.verticalCenter
                text: Lang.say("search")
                visible: input.text === ""
                opacity: Theme.dimGhost
                font.pixelSize: Theme.fsL
            }
        }

        PickList {
            id: list
            pick: root
            rowH: Theme.rowH
            values: root.view
            key: "id"
            visible: root.n > 0
            highlight: false

            delegate: Item {
                id: row
                required property var modelData
                required property int index

                y: row.index * Theme.rowH
                width: list.width
                height: Theme.rowH

                readonly property bool selected: root.selId !== "" && root.selId === row.modelData.id
                readonly property bool onscreen: row.index >= root.start && row.index < root.start + root.rows

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Theme.selInset
                    anchors.rightMargin: Theme.selInset
                    anchors.verticalCenter: parent.verticalCenter
                    height: Theme.rowH - Theme.selGap
                    radius: Theme.corner(height / 2)
                    color: Theme.selFill
                    border.width: Theme.surfaceBorderWidth
                    border.color: Theme.surfaceBorder
                    opacity: row.selected ? 1 : 0
                    antialiasing: true

                    Behavior on opacity { NumberAnimation { duration: root.snap ? 0 : Theme.selDuration; easing.type: Theme.ease } }
                }

                LauncherIcon {
                    id: icon
                    x: Theme.launchIconX
                    anchors.verticalCenter: parent.verticalCenter
                    source: root.iconFor(row.modelData.iconName)
                    fallbackText: row.modelData.name.charAt(0).toLowerCase() || "?"
                    selected: row.selected
                    hovered: area.containsMouse
                    pressed: area.pressed
                    snap: root.snap
                }

                Column {
                    anchors.left: icon.right
                    anchors.leftMargin: Theme.launchTextGap
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.rowR
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.launchTextRowGap

                    Txt {
                        width: parent.width
                        text: row.modelData.name
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        width: parent.width
                        text: row.modelData.comment || row.modelData.genericName
                        visible: text !== ""
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        opacity: Theme.dimSoft
                        font.pixelSize: Theme.fsXS
                    }
                }

                PickArea {
                    id: area
                    pick: root
                    at: row.index
                    live: row.onscreen
                    onClicked: {
                        root.sel = row.index
                        Launcher.run(root.view[root.sel])
                    }
                }
            }
        }

        Empty {
            text: "no results"
            visible: root.n === 0
        }
    }
}
