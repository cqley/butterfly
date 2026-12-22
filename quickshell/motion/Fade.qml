import qs.core
import QtQuick

Item {
    id: root
    property bool shown
    property bool ready: true
    property int rise: Theme.rise
    property int fall: Theme.fall
    property int curve: Theme.ease
    readonly property bool active: root.shown && root.ready

    opacity: 0
    visible: root.shown || opacity > 0

    states: State {
        name: "on"
        when: root.active
        PropertyChanges { root.opacity: 1 }
    }

    transitions: [
        Transition {
            to: "on"
            NumberAnimation {
                property: "opacity"
                duration: root.rise
                easing.type: root.curve
            }
        },
        Transition {
            from: "on"
            NumberAnimation {
                property: "opacity"
                duration: root.fall
                easing.type: root.curve
            }
        }
    ]
}
