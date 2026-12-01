import qs.core
import qs.motion
import QtQuick

Item {
    id: root
    default property alias content: col.data
    property bool shown: true
    property bool armed: false
    readonly property bool bouncy: root.shown && Theme.menuBounce

    width: parent ? parent.width : 0
    height: Math.max(0, Math.round(fold.shaped))
    enabled: root.shown

    onShownChanged: root.armed = true

    Spring {
        id: fold
        target: root.shown ? col.height : 0
        response: root.bouncy ? Theme.menuBounceResponse : Theme.islandResponse
        damping: root.bouncy ? Theme.menuBounceDamping : Theme.islandDamping
        reach: root.bouncy ? Theme.menuBounceReach : 0
        hold: Theme.springHold
        snap: !root.armed
    }

    Item {
        y: -1
        width: parent.width
        height: parent.height + 1
        clip: true
        opacity: Math.min(1, Math.max(0, (fold.shaped / Math.max(1, col.height) - Theme.settingsFoldFade) / (1 - 2 * Theme.settingsFoldFade)))

        Column {
            id: col
            y: 1
            width: parent.width

            function unmark() {
                for (let i = 0; i < children.length; i++)
                    if (children[i].hasOwnProperty("first"))
                        children[i].first = false
            }

            onChildrenChanged: unmark()
            Component.onCompleted: unmark()
        }
    }
}
