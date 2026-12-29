import qs.core
import qs.ui
import qs.features.launcher
import QtQuick

Pick {
    id: root
    readonly property bool typed: input.text.trim() !== ""
    readonly property var match: root.view[root.sel] || null

    view: root.typed ? Launcher.find(input.text) : []
    n: view.length
    width: Theme.wideW
    height: Theme.h
    owner: Theme.wide ? Launcher : null
    focusTarget: input
    onFresh: {
        reset()
        input.text = ""
    }

    WideTxt {
        id: prompt
        x: Theme.wideInset
        text: ">"
    }

    TextInput {
        id: input
        x: prompt.x + Math.ceil(prompt.width) + Theme.widePromptGap
        y: Theme.wideOffsetY
        width: Math.round(root.width / 2) - x
        height: parent.height
        verticalAlignment: TextInput.AlignVCenter
        color: Theme.clockInk
        selectionColor: Theme.accent
        selectedTextColor: Theme.bg
        selectByMouse: true
        font.family: Theme.wideFont
        font.pixelSize: Theme.widePx
        font.features: Theme.tabular
        renderType: TextInput.QtRendering
        clip: true
        onTextChanged: root.sel = 0

        Keys.onPressed: e => Binds.run(e, Object.assign(Binds.list((d, w) => root.move(d, w), () => root.n), {
            left: null,
            right: null,
            cancel: () => Launcher.open = false,
            accept: () => Launcher.run(root.match)
        }), "insert")
    }

    WideTxt {
        x: Math.round(root.width / 2) + Theme.widePromptGap
        width: root.width - Theme.wideInset - x
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        opacity: Theme.dimSoft
        text: root.match ? root.match.name.toLowerCase() : root.typed ? Lang.say("no results") : ""
    }
}
