import qs.core
import qs.ui
import QtQuick

Column {
    id: root
    property string title: ""
    default property alias content: col.data

    width: parent ? parent.width : 0
    spacing: Theme.settingsSidebarGap

    function markFirst() {
        const kids = col.children
        let seen = false
        for (let i = 0; i < kids.length; i++) {
            if (!kids[i].hasOwnProperty("first"))
                continue
            kids[i].first = !seen
            seen = true
        }
    }

    Txt {
        visible: root.title !== ""
        width: parent.width
        height: Theme.settingsSidebarItemH
        verticalAlignment: Text.AlignBottom
        leftPadding: Theme.settingsTitleInset
        bottomPadding: Theme.settingsTitleLift
        text: Lang.say(root.title)
        font.pixelSize: Theme.settingsSectionPx
        font.weight: Font.Normal
        color: Theme.settingsSectionInk
    }

    Rectangle {
        width: parent.width
        height: col.height
        radius: Theme.settingsCardRadius
        color: Theme.settingsCard
        border.width: Theme.settingsBorderWidth
        border.color: Theme.surfaceBorder
        antialiasing: true

        Column {
            id: col
            width: parent.width

            onChildrenChanged: root.markFirst()
            Component.onCompleted: root.markFirst()
        }
    }
}
