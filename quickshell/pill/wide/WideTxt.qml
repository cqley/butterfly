import qs.core
import QtQuick

Text {
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: Theme.wideOffsetY
    height: parent.height
    verticalAlignment: Text.AlignVCenter
    color: Theme.clockInk
    font.family: Lang.face(text, Theme.wideFont)
    font.pixelSize: Theme.widePx
    font.features: Theme.tabular
    renderType: Text.QtRendering
    textFormat: Text.PlainText
}
