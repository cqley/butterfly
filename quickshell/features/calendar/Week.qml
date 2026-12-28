import qs.core
import qs.motion
import qs.ui
import QtQuick

Panel {
    id: root
    property date now
    property int target: 0
    readonly property real pos: posMotion.shaped
    property int cells: Theme.weekCells
    property int lead: Theme.weekLead
    property real fadeSpan: Theme.weekFadeSpan
    property real fadeMin: Theme.weekFadeMin
    property real fadeCurve: Theme.weekFadeCurve
    property int slide: 0
    readonly property int center: (cells - 1) / 2
    readonly property int base: Math.floor(pos)
    readonly property real frac: pos - base

    width: Theme.gridW
    height: Theme.stripH
    clip: true

    onVisibleChanged: if (!visible) target = 0

    Spring {
        id: posMotion
        response: Theme.glideResponse
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
        settle: Theme.springSettle / Theme.cellW
        target: root.target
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

    Repeater {
        model: root.cells

        Item {
            required property int index
            readonly property int rel: root.base + index - root.center
            readonly property date d: new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate() + rel)
            readonly property bool today: rel === 0
            readonly property bool weekend: d.getDay() === 0 || d.getDay() === 6
            readonly property color tint: today ? Theme.accent : weekend ? Theme.redInk : Theme.fg

            x: (index - root.lead - root.frac) * Theme.cellW
            width: Theme.cellW
            height: Theme.stripH
            opacity: Math.max(root.fadeMin, Math.pow(Math.max(0, 1 - Math.abs(x + Theme.cellW / 2 - root.width / 2) / (Theme.cellW * root.fadeSpan)), root.fadeCurve))

            Rectangle {
                anchors.fill: parent
                radius: Theme.weekTodayR
                visible: today
                color: Theme.accent
                opacity: Theme.todayFill
            }

            Column {
                anchors.centerIn: parent
                spacing: Theme.weekGap

                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "smtwtfs"[d.getDay()]
                    color: tint
                    font.pixelSize: Theme.fsXXS
                }

                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: d.getDate()
                    color: tint
                    font.pixelSize: Theme.fsXL
                    font.weight: today ? Theme.boldWeight : Font.Medium
                    font.variableAxes: today ? Theme.bold : ({})
                }
            }
        }
    }

    Keys.onPressed: e => Binds.run(e, {
        left: () => root.target--,
        right: () => root.target++,
        up: () => root.target -= Theme.weekDays,
        down: () => root.target += Theme.weekDays,
        top: () => root.target = 0,
        home: () => root.target = 0
    }, "hold")

    Wheel {
        anchors.fill: parent
        onStep: n => root.target += n
    }
}
