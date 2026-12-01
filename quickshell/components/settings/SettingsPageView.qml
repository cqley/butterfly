import "../core"
import QtQuick

Flickable {
    id: root
    property var category: null
    readonly property bool ready: loader.status === Loader.Ready
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    contentWidth: width
    contentHeight: loader.height

    property bool atEnd: false

    onCategoryChanged: contentY = 0
    onContentYChanged: atEnd = contentHeight > height && contentY >= contentHeight - height - 1
    onContentHeightChanged: {
        const end = Math.max(0, contentHeight - height)
        if (atEnd || contentY > end)
            contentY = end
    }

    Loader {
        id: loader
        asynchronous: true
        width: root.width
        height: item ? item.implicitHeight : 0
        source: root.category ? root.category.page : ""
    }
}
