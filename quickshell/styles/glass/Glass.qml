import qs.core
import qs.motion
import QtQuick

Item {
    id: root
    property real radius: 0
    property real topRadius: radius
    property real ear: 0
    property real lift: 0
    property bool hot: false
    property point pointer: Qt.point(0, 0)
    property var track
    readonly property bool ready: !!cur || flat
    readonly property string path: Theme.pal && Theme.pal.wallpaper ? String(Theme.pal.wallpaper) : ""
    readonly property size screen: Theme.shellScreens.length ? Qt.size(Theme.shellScreens[0].width, Theme.shellScreens[0].height) : Qt.size(1920, 1080)
    readonly property real padX: Math.ceil(root.ear) + Theme.glassPad
    readonly property real padY: Theme.glassPad

    property real aim: Theme.glassRest

    function map(img) {
        const tw = Math.max(1, img.implicitWidth)
        const th = Math.max(1, img.implicitHeight)
        const c = Math.min(tw / root.screen.width, th / root.screen.height)
        return Qt.vector4d(c / tw, c / th, (tw - root.screen.width * c) / 2 / tw, (th - root.screen.height * c) / 2 / th)
    }

    function turn(a) {
        let d = (a - root.aim) % (2 * Math.PI)
        if (d > Math.PI)
            d -= 2 * Math.PI
        if (d < -Math.PI)
            d += 2 * Math.PI
        root.aim += d
    }

    onPointerChanged: if (root.hot) root.turn(Math.atan2(root.pointer.x - root.width / 2, -(root.pointer.y - root.height / 2) * root.width / Math.max(1, root.height)))
    onHotChanged: if (!root.hot) root.turn(Theme.glassRest)

    Spring {
        id: beam
        target: root.aim
        response: Theme.glassLightResponse
        damping: Theme.glassLightDamping
        hold: Theme.springHold
        Component.onCompleted: land(target)
    }

    Spring {
        id: glow
        target: root.hot ? Theme.glassLightHot : Theme.glassLight
        response: Theme.speedResponse
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
        hold: Theme.springHold
    }

    component Slot: Item {
        property string src: ""
        readonly property alias sharp: sharpImg
        readonly property alias soft: softImg
        readonly property bool done: src !== "" && sharpImg.status === Image.Ready && softImg.status === Image.Ready
        readonly property bool failed: src !== "" && (sharpImg.status === Image.Error || softImg.status === Image.Error)
        visible: false

        Image {
            id: sharpImg
            source: parent.src
            sourceSize: root.screen
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
        }

        Image {
            id: softImg
            source: parent.src
            sourceSize: Qt.size(Math.ceil(root.screen.width / Theme.glassSoftScale), Math.ceil(root.screen.height / Theme.glassSoftScale))
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
            smooth: true
        }
    }

    property Item cur: null
    readonly property Item next: cur === slotA ? slotB : slotA
    readonly property string want: Theme.glass ? Theme.url(root.path) : ""
    readonly property bool flat: Theme.glass && !cur && (want === "" || next.failed)

    function load() {
        if (!Theme.glass) {
            cur = null
            slotA.src = ""
            slotB.src = ""
        } else if (want !== "" && (!cur || cur.src !== want)) {
            next.src = want
        }
    }

    function land(s) {
        if (s.src !== root.want)
            return
        if (s.done && s !== cur) {
            const old = cur
            cur = s
            if (old)
                old.src = ""
        } else if (s.failed) {
            console.warn("glass: cannot load wallpaper " + s.src + (cur ? ", keeping the previous one" : ", using flat glass"))
        }
    }

    onWantChanged: load()
    Component.onCompleted: load()

    Slot {
        id: slotA
        onDoneChanged: root.land(slotA)
        onFailedChanged: root.land(slotA)
    }

    Slot {
        id: slotB
        onDoneChanged: root.land(slotB)
        onFailedChanged: root.land(slotB)
    }

    Rectangle {
        id: flatFill
        width: 4
        height: 4
        color: Theme.bg
        visible: false
    }

    ShaderEffectSource {
        id: flatTex
        width: 4
        height: 4
        visible: false
        sourceItem: root.flat ? flatFill : null
    }

    ShaderEffect {
        id: fx
        x: -root.padX
        y: -root.padY
        width: root.width + 2 * root.padX
        height: root.height + 2 * root.padY
        visible: root.ready
        fragmentShader: Qt.resolvedUrl("glass.qsb")
        property variant sharp: root.cur ? root.cur.sharp : flatTex
        property variant soft: root.cur ? root.cur.soft : flatTex
        readonly property var box: {
            void root.track; void root.x; void root.y; void root.width; void root.height; void fx.width; void fx.height
            const a = fx.mapToItem(null, 0, 0)
            const b = fx.mapToItem(null, fx.width, fx.height)
            return [a, b]
        }
        property vector2d itemSize: Qt.vector2d(width, height)
        property vector4d shape: Qt.vector4d(root.padX, root.padY, root.width, root.height)
        property vector2d itemPos: Qt.vector2d(box[0].x, box[0].y)
        property vector2d itemScale: Qt.vector2d((box[1].x - box[0].x) / Math.max(1, width), (box[1].y - box[0].y) / Math.max(1, height))
        property vector4d sharpMap: root.cur ? root.map(root.cur.sharp) : Qt.vector4d(0, 0, 0.5, 0.5)
        property vector4d softMap: root.cur ? root.map(root.cur.soft) : Qt.vector4d(0, 0, 0.5, 0.5)
        property vector2d softTexel: root.cur ? Qt.vector2d(1 / Math.max(1, root.cur.soft.implicitWidth), 1 / Math.max(1, root.cur.soft.implicitHeight)) : Qt.vector2d(0, 0)
        property real radius: root.radius
        property real topRadius: root.topRadius
        property real ear: root.ear
        property real lift: root.lift
        property real rim: Math.min(Theme.glassRim, Math.min(root.width, root.height) * 0.4)
        property real bend: Theme.glassBend
        property real spread: Theme.glassSpread
        property real angle: beam.shaped
        property real light: glow.shaped
        property real edge: Theme.pillBorderOpacity
        property real halo: Theme.pillHaloSpread
        property real shade: Theme.pillHaloOpacity
        property color tint: Qt.rgba(Theme.bg.r, Theme.bg.g, Theme.bg.b, Theme.glassTint)
    }
}
