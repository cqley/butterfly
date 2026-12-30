import qs.core
import QtQuick

Text {
    color: Theme.fg
    font.family: Lang.face(text, Theme.font)
    font.pixelSize: Theme.fsM
    font.weight: Font.Medium
    renderType: Text.QtRendering
    textFormat: Text.PlainText
    transform: Translate {
        y: Math.round(Theme.retroTextK * font.pixelSize)
    }
}
