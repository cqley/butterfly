import qs.core
import qs.ui
import QtQuick

RollTxt {
    anchors.verticalCenter: parent.verticalCenter
    anchors.verticalCenterOffset: Theme.wideOffsetY
    width: implicitWidth
    height: parent.height
    inked: false
    color: Theme.clockInk
    font.family: Theme.wideFont
    font.weight: Font.Normal
    font.pixelSize: Theme.widePx
    font.features: Theme.tabular
}
