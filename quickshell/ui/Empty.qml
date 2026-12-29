import qs.core
import QtQuick

Item {
    property string text: ""

    width: parent ? parent.width : 0
    height: label.implicitHeight + Theme.emptyPad

    Txt {
        id: label
        text: Lang.say(parent.text)
        anchors.centerIn: parent
        opacity: Theme.dimEmpty
    }
}
