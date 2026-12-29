import qs.core
import qs.motion
import qs.ui
import qs.features.notifications
import qs.styles.retro
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell.Widgets

Panel {
    id: root
    readonly property var p: Media.player
    readonly property real len: p && p.lengthSupported && p.length > 0 && p.length <= Theme.mediaLenCap ? p.length : 0
    readonly property real pos: p && p.positionSupported ? p.position : 0
    readonly property bool seekable: p !== null && p.canSeek && p.positionSupported && len > 0
    readonly property bool raisable: p !== null && (p.canRaise || Media.nameFor(p) !== "")
    readonly property bool srcOn: p !== null && p.isPlaying
    readonly property string srcTitle: Media.title
    readonly property string srcArtist: p ? p.trackArtist || "" : ""
    readonly property string srcArt: Media.artUrl
    readonly property string srcKey: Media.trackKey
    readonly property real srcFrac: len > 0 && !settle.running ? Math.max(0, Math.min(1, (scrubbing ? scrub : pos) / len)) : 0
    property bool on: false
    property string title: ""
    property string artist: ""
    property string artUrl: ""
    property string artKey: ""
    property real frac: 0
    property real dur: 0
    property bool scrubbing: false
    property real scrub: 0
    property int slide: 0
    readonly property int elapsed: Math.floor(frac * dur)
    readonly property int remain: Math.max(0, Math.round(dur - frac * dur))
    readonly property string artSource: Media.sourceFor(artUrl, artKey)

    onLenChanged: if (Media.player) dur = len
    onSrcOnChanged: if (Media.player) on = srcOn
    onSrcTitleChanged: if (Media.player) title = srcTitle
    onSrcArtistChanged: if (Media.player) artist = srcArtist
    onSrcArtChanged: if (Media.player) artUrl = srcArt
    onSrcKeyChanged: if (Media.player) artKey = srcKey
    onSrcFracChanged: if (Media.player) frac = srcFrac

    onPChanged: {
        scrubbing = false
        scrub = 0
        hold()
    }

    onVisibleChanged: if (!visible) {
        scrubbing = false
        scrub = 0
    } else if (!Media.player)
        clear()

    Component.onCompleted: hold()

    width: Theme.mediaW
    height: Theme.artS

    transform: Translate {
        y: slideMotion.value
    }

    Spring {
        id: slideMotion
        target: root.active ? 0 : root.slide
        response: Theme.islandContentResponse
        damping: Theme.islandContentDamping
    }

    function hold() {
        if (!p)
            return
        on = srcOn
        title = srcTitle
        artist = srcArtist
        artUrl = srcArt
        artKey = srcKey
        frac = srcFrac
        dur = len
    }

    function clear() {
        on = false
        title = ""
        artist = ""
        artUrl = ""
        artKey = ""
        frac = 0
        dur = 0
    }

    function seekTo(x, w) {
        if (!root.seekable)
            return
        const f = Math.max(0, Math.min(1, x / w))
        root.p.position = f * root.len
    }

    function skip(d) {
        if (root.seekable)
            root.p.position = Math.max(0, Math.min(root.len, root.p.position + d * Theme.mediaSeekStep))
    }

    function raise() {
        if (!root.raisable)
            return
        if (root.p.canRaise)
            root.p.raise()
        Notifs.raise(root.p.desktopEntry, root.p.identity, root.p.trackTitle)
        Modal.dismiss()
    }

    function pad(n) {
        return n < 10 ? "0" + n : "" + n
    }

    function clock(t) {
        const n = Math.max(0, Math.floor(t))
        const s = n % 60
        const m = Math.floor(n / 60) % 60
        const h = Math.floor(n / 3600)
        if (h === 0)
            return pad(m) + ":" + pad(s)
        return h + ":" + pad(m) + ":" + pad(s)
    }

    Keys.onPressed: e => Binds.run(e, {
        accept: playBtn.press,
        second: root.raise,
        left: prevBtn.press,
        right: nextBtn.press,
        up: () => root.skip(1),
        down: () => root.skip(-1)
    })

    Timer {
        id: settle
        interval: Theme.mediaTrackSettle
    }

    Connections {
        target: root.p
        function onTrackChanged() {
            root.scrubbing = false
            root.frac = 0
            settle.restart()
        }
    }

    FrameAnimation {
        running: root.visible && root.srcOn && !root.scrubbing
        onTriggered: if (root.p && root.p.positionSupported) root.p.positionChanged()
    }

    Item {
        x: -Theme.mediaCoverInset
        y: -Theme.mediaCoverInset
        width: Theme.mediaW + 2 * Theme.mediaCoverInset
        height: Theme.artS + 2 * Theme.mediaCoverInset
        visible: Theme.mediaCover

        ClippingRectangle {
            anchors.fill: parent
            radius: Theme.mediaCoverR
            color: Theme.chip
            antialiasing: true

            Item {
                x: -Theme.mediaCoverBleed
                y: -Theme.mediaCoverBleed
                width: parent.width + 2 * Theme.mediaCoverBleed
                height: parent.height + 2 * Theme.mediaCoverBleed

                StableImage {
                    anchors.fill: parent
                    source: Theme.mediaCover ? root.artSource : ""
                    fade: Theme.artFade
                    opaque: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize: Qt.size(Theme.mediaCoverSource, Theme.mediaCoverSource)
                    layer.enabled: Theme.mediaCover
                    layer.effect: MultiEffect {
                        autoPaddingEnabled: false
                        blurEnabled: true
                        blur: 1
                        blurMax: Theme.mediaCoverBlurMax
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.mediaCoverShade
                opacity: Theme.mediaCoverDim
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.mediaCoverR
            color: "transparent"
            border.width: Theme.surfaceBorderWidth
            border.color: Theme.surfaceBorder
            antialiasing: true
        }
    }

    Item {
        id: art
        visible: !Theme.mediaCover
        x: Theme.surfaceBorderWidth
        y: Theme.surfaceBorderWidth
        width: Theme.artS - 2 * Theme.surfaceBorderWidth
        height: Theme.artS - 2 * Theme.surfaceBorderWidth
        transformOrigin: Item.Center
        scale: artScale.shaped

        ScaleSpring {
            id: artScale
            size: Theme.artS
            response: Theme.springFor(Theme.mediaArtDuration)
            target: (root.on ? 1 : Theme.mediaPausedArt)
                * (artArea.pressed ? Theme.feedbackPressScale : artArea.containsMouse ? Theme.feedbackHoverScale : 1)
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.artR - Theme.surfaceBorderWidth
            color: Theme.chip
            antialiasing: true
            visible: img.coverage < 1
        }

        StableImage {
            id: img
            anchors.fill: parent
            source: root.artSource
            retries: 2
            fade: Theme.artFade
            opaque: true
            radius: Theme.artR - Theme.surfaceBorderWidth
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(Theme.artS * 2, Theme.artS * 2)
        }

        Shape {
            x: Theme.mid(art.width, width)
            y: Theme.mid(art.height, height)
            width: Theme.iconGrid
            height: Theme.iconGrid
            scale: Theme.artGlyph / Theme.iconGrid
            opacity: Theme.dimGhost * (1 - img.coverage)
            visible: opacity > 0
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: Theme.glyphStroke(Theme.artGlyph)
                strokeColor: Theme.fg
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg { path: Theme.artNotePath }
            }
        }
    }

    Rectangle {
        visible: !Theme.mediaCover
        width: Theme.artS
        height: Theme.artS
        radius: Theme.artR
        scale: art.scale
        transformOrigin: Item.Center
        color: "transparent"
        border.width: Theme.surfaceBorderWidth
        border.color: artArea.containsMouse ? Theme.mediaArtBorderHover : Theme.surfaceBorder
        antialiasing: true

        Behavior on border.color { ColorAnimation { duration: Theme.feedbackDuration } }
    }

    MouseArea {
        id: artArea
        visible: !Theme.mediaCover
        width: Theme.artS
        height: Theme.artS
        hoverEnabled: true
        acceptedButtons: root.raisable ? Qt.LeftButton : Qt.NoButton
        cursorShape: root.raisable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.raise()
    }

    Item {
        x: Theme.mediaCover ? 0 : Theme.artS + Theme.mediaGap
        width: Theme.mediaW - x
        height: Theme.artS

        Column {
            width: parent.width
            spacing: Theme.mediaTextGap

            Item {
                id: titleBox
                readonly property real over: Math.max(0, Math.floor(metrics.width - width))
                readonly property bool rolling: Theme.mediaScroll && over > 0
                readonly property int travel: Math.max(Theme.fast, Math.round(over / Theme.mediaScrollSpeed * 1000))
                property real roll: 0

                function rewind() {
                    titleBox.roll = 0
                    if (roller.running)
                        roller.restart()
                }

                onRollingChanged: titleBox.rewind()

                width: parent.width
                height: Theme.mediaTitleH
                clip: rolling

                TextMetrics {
                    id: metrics
                    font: label.font
                    text: label.text
                }

                Txt {
                    id: label
                    color: Theme.mediaInk
                    x: titleBox.rolling ? -titleBox.over * titleBox.roll : 0
                    width: parent.width
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: root.title !== "" ? root.title : Lang.say("nothing playing")
                    horizontalAlignment: Theme.mediaCover && !titleBox.rolling ? Text.AlignHCenter : Text.AlignLeft
                    onTextChanged: titleBox.rewind()
                    elide: titleBox.rolling ? Text.ElideNone : Text.ElideRight
                    maximumLineCount: 1
                    font.pixelSize: Theme.fsL
                    font.weight: Font.DemiBold
                }

                SequentialAnimation {
                    id: roller
                    running: titleBox.rolling && root.visible
                    loops: Animation.Infinite

                    PauseAnimation { duration: Theme.mediaScrollHold }

                    NumberAnimation {
                        target: titleBox
                        property: "roll"
                        from: 0
                        to: 1
                        duration: titleBox.travel
                    }

                    PauseAnimation { duration: Theme.mediaScrollHold }

                    NumberAnimation {
                        target: titleBox
                        property: "roll"
                        from: 1
                        to: 0
                        duration: titleBox.travel
                    }
                }
            }

            Txt {
                width: parent.width
                height: Theme.mediaArtistH
                color: Theme.mediaInk
                verticalAlignment: Text.AlignVCenter
                text: root.artist
                horizontalAlignment: Theme.mediaCover ? Text.AlignHCenter : Text.AlignLeft
                visible: text !== ""
                elide: Text.ElideRight
                maximumLineCount: 1
                opacity: Theme.dimMuted
                font.pixelSize: Theme.fsS
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round((Theme.mediaTitleH + Theme.mediaTextGap + Theme.mediaArtistH + bar.y - height) / 2)
            spacing: Theme.mediaCtlGap

            Btn {
                id: prevBtn
                dir: -1
                path: "M22 5L11.25 12L22 19Z M12.75 5L2 12L12.75 19Z"
                player: root.p
                can: root.p !== null && root.p.canGoPrevious
                onClicked: if (root.p !== null && root.p.canGoPrevious) root.p.previous()
            }

            Btn {
                id: playBtn
                primary: true
                dx: root.on ? 0 : Theme.playNudge
                path: root.on ? "M6 5.5H8.5V18.5H6Z M15.5 5.5H18V18.5H15.5Z" : "M7.5 5L20.5 12L7.5 19Z"
                player: root.p
                can: root.p !== null && root.p.canTogglePlaying
                onClicked: if (root.p !== null && root.p.canTogglePlaying) root.p.togglePlaying()
            }

            Btn {
                id: nextBtn
                dir: 1
                path: "M2 5L12.75 12L2 19Z M11.25 5L22 12L11.25 19Z"
                player: root.p
                can: root.p !== null && root.p.canGoNext
                onClicked: if (root.p !== null && root.p.canGoNext) root.p.next()
            }
        }

        Rectangle {
            id: bar
            y: barLift.shaped
            x: Theme.mediaCover ? Theme.mediaCoverBarInset : 0
            width: parent.width - 2 * x
            height: Theme.barH
            radius: Theme.corner(height / 2)
            color: Theme.retro ? Theme.retroWell : Theme.mediaTrack
            antialiasing: true

            Spring {
                id: barLift
                response: Theme.glideResponse
                settle: Theme.springSettle
                target: bar.parent.height - bar.height - (Theme.mediaTimes ? Theme.mediaTimeGap + Theme.mediaTimeH : 0)
            }

            Rectangle {
                width: parent.width * root.frac
                height: parent.height
                radius: Theme.corner(Math.min(height / 2, width / 2))
                color: Theme.accent
                antialiasing: true
            }

            Edge { sunk: true }

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -Theme.barHit
                anchors.bottomMargin: -Theme.barHit
                enabled: root.seekable
                cursorShape: Qt.PointingHandCursor
                onPressed: m => {
                    root.scrubbing = true
                    root.scrub = Math.max(0, Math.min(1, m.x / width)) * root.len
                }
                onPositionChanged: m => {
                    if (!root.scrubbing)
                        return
                    root.scrub = Math.max(0, Math.min(1, m.x / width)) * root.len
                }
                onReleased: m => {
                    root.seekTo(m.x, width)
                    root.scrubbing = false
                }
                onCanceled: root.scrubbing = false
            }
        }

        Txt {
            x: bar.x
            color: Theme.mediaInk
            y: parent.height - Theme.mediaTimeH
            height: Theme.mediaTimeH
            verticalAlignment: Text.AlignVCenter
            visible: opacity > 0.004
            font.pixelSize: Theme.fsXS
            opacity: Theme.mediaTimes && root.dur > 0 ? Theme.dimMuted : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
            }
            font.features: Theme.tabular
            text: root.clock(root.elapsed)
        }

        Txt {
            anchors.right: parent.right
            color: Theme.mediaInk
            anchors.rightMargin: bar.x
            y: parent.height - Theme.mediaTimeH
            height: Theme.mediaTimeH
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignRight
            visible: opacity > 0.004
            font.pixelSize: Theme.fsXS
            opacity: Theme.mediaTimes && root.dur > 0 ? Theme.dimHint : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.glide; easing.type: Theme.ease }
            }
            font.features: Theme.tabular
            text: Theme.mediaRemainChar + root.clock(root.remain)
        }
    }
}
