import qs.core
import qs.pill
import QtQuick

Item {
    id: root
    property date now
    property var leftModules: []
    property var rightModules: []
    property point lockShift: Qt.point(0, 0)
    property real lockScale: 1
    property real clockVeil: 1
    readonly property real clockMid: time.x + time.width / 2

    WideClock {
        id: date
        x: Theme.wideInset
        text: Qt.formatDateTime(root.now, Theme.wideDate)
    }

    IconRow {
        x: date.x + Math.ceil(date.width)
        y: Theme.wideOffsetY
        modules: root.leftModules
    }

    LetterWheel {
        x: Math.round((root.width - width) / 2)
        width: implicitWidth
        height: root.height
    }

    IconRow {
        x: time.x - width
        y: Theme.wideOffsetY
        clockEnd: true
        modules: root.rightModules
    }

    WideClock {
        id: time
        x: Math.round(root.width - Theme.wideInset - width)
        text: Theme.clockText(root.now)
        opacity: root.clockVeil
        transform: [
            Scale {
                origin.x: time.width / 2
                origin.y: time.height / 2
                xScale: root.lockScale
                yScale: root.lockScale
            },
            Translate {
                x: root.lockShift.x
                y: root.lockShift.y
            }
        ]
    }
}
