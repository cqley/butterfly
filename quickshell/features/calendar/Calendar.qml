import qs.core
import qs.motion
import qs.ui
import QtQuick

Panel {
    id: root
    property date now
    property int months: 0
    property int last: 0
    property int cw: Theme.cellW
    property int ch: Theme.cellH
    property int px: Theme.fsM
    property int slide: 0
    readonly property int gw: cw * Theme.weekDays
    readonly property date view: new Date(now.getFullYear(), now.getMonth() + months, 1)
    readonly property int first: view.getDay()
    readonly property int rows: Math.ceil((first + new Date(view.getFullYear(), view.getMonth() + 1, 0).getDate()) / Theme.weekDays)

    width: col.width
    height: col.height

    onVisibleChanged: if (!visible) months = 0
    onMonthsChanged: {
        grid.y = months > last ? Theme.calSlide : -Theme.calSlide
        grid.opacity = 0
        last = months
        settle.restart()
    }

    transform: Translate {
        y: slideMotion.value
    }

    Spring {
        id: slideMotion
        target: root.active ? 0 : root.slide
        response: Theme.islandContentResponse
        damping: Theme.islandContentDamping
    }

    ParallelAnimation {
        id: settle
        NumberAnimation { target: grid; property: "y"; to: 0; duration: Theme.glide; easing.type: Theme.ease }
        NumberAnimation { target: grid; property: "opacity"; to: 1; duration: Theme.glide; easing.type: Theme.ease }
    }

    Column {
        id: col
        spacing: Theme.calGap

        Txt {
            x: Theme.calTitleX
            text: Qt.formatDate(root.view, "MMMM yyyy").toLowerCase()
            font.pixelSize: Theme.fsL
            font.weight: Font.DemiBold
        }

        Item {
            width: root.gw
            height: grid.height

            Grid {
                id: grid
                columns: Theme.weekDays

                Repeater {
                    model: Theme.weekDays

                    Txt {
                        required property int index
                        width: root.cw
                        height: Theme.calHeadH
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "smtwtfs"[index]
                        color: index === 0 || index === Theme.weekDays - 1 ? Theme.redInk : Theme.fg
                        opacity: Theme.dimMid
                        font.pixelSize: Theme.fsXS
                    }
                }

                Repeater {
                    model: root.rows * Theme.weekDays

                    Item {
                        required property int index
                        readonly property date d: new Date(root.view.getFullYear(), root.view.getMonth(), index - root.first + 1)
                        readonly property bool inMonth: d.getMonth() === root.view.getMonth()
                        readonly property bool today: d.getFullYear() === root.now.getFullYear() && d.getMonth() === root.now.getMonth() && d.getDate() === root.now.getDate()
                        readonly property bool weekend: index % Theme.weekDays === 0 || index % Theme.weekDays === Theme.weekDays - 1

                        width: root.cw
                        height: root.ch
                        opacity: inMonth ? 1 : Theme.outMonth

                        Rectangle {
                            anchors.centerIn: parent
                            width: Math.round(root.ch * Theme.calTodayScale)
                            height: width
                            radius: Theme.corner(width / 2)
                            visible: today
                            color: Theme.accent
                            opacity: Theme.todayFill
                        }

                        Txt {
                            anchors.centerIn: parent
                            text: d.getDate()
                            color: today ? Theme.accent : weekend ? Theme.redInk : Theme.fg
                            font.pixelSize: root.px
                            font.weight: today ? Theme.boldWeight : Font.Medium
                            font.variableAxes: today ? Theme.bold : ({})
                        }
                    }
                }
            }
        }
    }

    Keys.onPressed: e => Binds.run(e, {
        left: () => root.months--,
        right: () => root.months++,
        up: () => root.months -= Theme.yearMonths,
        down: () => root.months += Theme.yearMonths,
        top: () => root.months = 0,
        home: () => root.months = 0
    }, "hold")

    Wheel {
        anchors.fill: parent
        onStep: n => root.months += n
    }
}
