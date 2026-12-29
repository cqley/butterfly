import qs.core
import qs.motion
import qs.ui
import qs.styles.glass
import qs.styles.paper
import qs.styles.retro
import QtQuick
import QtQuick.Effects
import Quickshell.Widgets

Item {
    id: popup
    property bool shown: Settings.open
    readonly property bool alive: pop.shaped > 0 || popup.shown
    readonly property real settle: Math.max(0, Math.min(1, pop.shaped))
    readonly property real contentProgress: Math.max(0, Math.min(1,
        (popup.settle - Theme.settingsContentDelay) / (1 - Theme.settingsContentDelay)))

    width: Theme.settingsW
    height: Settings.span + Theme.settingsPad + Theme.settingsPadBottom
    x: parent ? Theme.mid(parent.width, width) : 0
    y: parent ? Theme.mid(parent.height, height) : 0
    visible: popup.alive
    opacity: Math.max(0, Math.min(1, popup.settle / Theme.settingsBoxFadeIn))

    transform: Scale {
        origin.x: popup.width / 2
        origin.y: popup.height / 2
        xScale: Theme.settingsScaleFrom + (1 - Theme.settingsScaleFrom) * popup.settle
        yScale: Theme.settingsScaleFrom + (1 - Theme.settingsScaleFrom) * popup.settle
    }

    Spring {
        id: pop
        target: popup.shown ? 1 : 0
        hold: popup.shown ? Theme.settingsSettleHold : Theme.settingsCloseHold
        response: Theme.settingsPopResponse
        damping: Theme.settingsPopDamping
        epsilon: Theme.springUnitEps
        rest: Theme.springUnitStop
    }

    onShownChanged: if (shown) keys.forceActiveFocus()

    Shadow {
        anchors.fill: shell
        radius: shell.radius
        cached: true
    }

    Glass {
        id: glass
        anchors.fill: parent
        visible: Theme.glass && ready
        radius: Theme.settingsRadius
        track: [popup.x, popup.y, popup.settle]
        hot: glassHover.hovered
        pointer: glassHover.point.position
    }

    HoverHandler {
        id: glassHover
        enabled: glass.visible
    }

    Bevel {
        anchors.fill: parent
        visible: Theme.retro
    }

    Sheet {
        anchors.fill: parent
        origin: Qt.point(0, 0)
    }

    Tape {
        x: Theme.mid(parent.width, width)
        y: -Math.round(height * 0.6)
        z: 1
    }

    ClippingRectangle {
        id: shell
        anchors.fill: parent
        radius: Theme.settingsRadius
        color: glass.visible || Theme.retro || Theme.paper ? "transparent" : Qt.rgba(Theme.settingsBg.r, Theme.settingsBg.g, Theme.settingsBg.b, Theme.settingsBgOpacity)
        border.width: Theme.settingsBorderWidth
        border.color: glass.visible || Theme.retro || Theme.paper ? "transparent" : Theme.wash(Theme.settingsBorderOpacity)

        FocusScope {
            id: keys
            anchors.fill: parent
            focus: popup.shown
            opacity: popup.contentProgress
            scale: Theme.settingsContentScaleFrom + (1 - Theme.settingsContentScaleFrom) * popup.contentProgress

            Keys.onPressed: e => {
                Settings.keyNav = true
                const page = d => view.contentY = Math.max(0, Math.min(Math.max(0, view.contentHeight - view.height), view.contentY + d * view.height))
                Binds.run(e, {
                    cancel: () => Settings.open = false,
                    pageDown: () => page(1),
                    pageUp: () => page(-1)
                })
            }

            FocusScope {
                id: sidebar
                x: Theme.settingsPad
                y: Theme.settingsPad
                width: Theme.settingsSidebarW
                height: parent.height - Theme.settingsPad - Theme.settingsPadBottom
                focus: true

                Rectangle {
                    width: parent.width
                    height: Theme.settingsSidebarItemH
                    y: Math.round(mark.value)
                    radius: Theme.settingsSidebarItemRadius
                    color: Theme.settingsHover
                    border.width: Theme.surfaceBorderWidth
                    border.color: Theme.surfaceBorderHover
                    antialiasing: true

                    Spring {
                        id: mark
                        target: Settings.tabY(Settings.selected)
                        response: Theme.settingsMoveResponse
                        damping: Theme.settingsMoveDamping
                        epsilon: Theme.settleEps
                    }
                }

                Repeater {
                    model: Settings.sections

                    Rectangle {
                        required property int index
                        readonly property int next: Settings.categories.findIndex(c => c.section === index + 1)
                        y: Settings.tabY(next) - Math.ceil((Theme.settingsSectionGap + Theme.settingsSidebarGap) / 2)
                        width: parent.width
                        height: 1
                        color: Theme.settingsDivider
                    }
                }

                Repeater {
                    model: Settings.categories

                    delegate: SettingsSidebarItem {
                        required property var modelData
                        required property int index
                        y: Settings.tabY(index)
                        icon: modelData.icon
                        label: modelData.label
                        selected: Settings.selected === index
                        focus: index === 0
                        onActivated: Settings.selected = index
                        onSelectedChanged: if (selected && sidebar.activeFocus) forceActiveFocus()
                        onStepped: d => Settings.move(d)
                    }
                }
            }

            Rectangle {
                x: Math.round(sidebar.x + sidebar.width + (Theme.settingsGap - width) / 2)
                y: Theme.settingsPad
                width: 1
                height: parent.height - Theme.settingsPad - Theme.settingsPadBottom
                color: Theme.settingsDivider
            }

            Item {
                x: sidebar.x + sidebar.width + Theme.settingsGap
                y: Theme.settingsPad
                width: parent.width - x - Theme.settingsPad
                height: parent.height - Theme.settingsPad - Theme.settingsPadBottom
                clip: true

                Item {
                    id: scrollFade
                    readonly property real headFade: Math.max(0, Math.min(1, view.contentY / Theme.settingsEdgeRamp))
                    readonly property real tailFade: Math.max(0, Math.min(1, (view.contentHeight - view.height - view.contentY) / Theme.settingsEdgeRamp))
                    readonly property real edge: Theme.settingsEdgeFade / Math.max(1, height)

                    function mask(a) { return Qt.rgba(1, 1, 1, 1 - a) }
                    function bg(a) { return Qt.rgba(Theme.settingsBg.r, Theme.settingsBg.g, Theme.settingsBg.b, a) }
                    anchors.fill: parent
                    visible: false
                    layer.enabled: glass.visible || Theme.paper

                    Rectangle {
                        anchors.fill: parent
                        gradient: Gradient {
                            GradientStop { position: 0; color: scrollFade.mask(scrollFade.headFade) }
                            GradientStop { position: 0.14 * scrollFade.edge; color: scrollFade.mask(scrollFade.headFade) }
                            GradientStop { position: 0.355 * scrollFade.edge; color: scrollFade.mask(0.844 * scrollFade.headFade) }
                            GradientStop { position: 0.57 * scrollFade.edge; color: scrollFade.mask(0.5 * scrollFade.headFade) }
                            GradientStop { position: 0.785 * scrollFade.edge; color: scrollFade.mask(0.156 * scrollFade.headFade) }
                            GradientStop { position: scrollFade.edge; color: "white" }
                            GradientStop { position: 1 - scrollFade.edge; color: "white" }
                            GradientStop { position: 1 - 0.785 * scrollFade.edge; color: scrollFade.mask(0.156 * scrollFade.tailFade) }
                            GradientStop { position: 1 - 0.57 * scrollFade.edge; color: scrollFade.mask(0.5 * scrollFade.tailFade) }
                            GradientStop { position: 1 - 0.355 * scrollFade.edge; color: scrollFade.mask(0.844 * scrollFade.tailFade) }
                            GradientStop { position: 1 - 0.14 * scrollFade.edge; color: scrollFade.mask(scrollFade.tailFade) }
                            GradientStop { position: 1; color: scrollFade.mask(scrollFade.tailFade) }
                        }
                    }
                }

                Item {
                    id: stage
                    anchors.fill: parent
                    layer.enabled: glass.visible || Theme.paper
                    layer.textureSize: {
                        const s = (Theme.settingsScaleFrom + (1 - Theme.settingsScaleFrom) * popup.settle) * keys.scale
                        return Qt.size(Math.ceil(stage.width * s), Math.ceil(stage.height * s))
                    }
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskSource: scrollFade
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                    }

                    property int shownIndex: 0
                    property bool churn: false

                    function retarget(to, ms) {
                        pageFade.stop()
                        pageFade.duration = ms
                        pageFade.to = to
                        pageFade.start()
                    }

                    function reveal() {
                        if (!stage.churn && view.ready && view.opacity < 1)
                            stage.retarget(1, Theme.rise)
                    }

                    Component.onCompleted: {
                        stage.shownIndex = Settings.selected
                        stage.reveal()
                    }

                    Connections {
                        target: Settings
                        function onSelectedChanged() {
                            stage.churn = true
                            stage.retarget(0, Theme.fall)
                        }
                    }

                    NumberAnimation {
                        id: pageFade
                        target: view
                        property: "opacity"
                        easing.type: Theme.ease

                        onFinished: {
                            if (!stage.churn)
                                return
                            stage.shownIndex = Settings.selected
                            stage.churn = false
                            stage.reveal()
                        }
                    }

                    SettingsPageView {
                        id: view
                        anchors.fill: parent
                        category: Settings.categories[stage.shownIndex]
                        opacity: 0

                        onReadyChanged: stage.reveal()
                    }
                }

                Rectangle {
                    width: parent.width
                    height: Theme.settingsEdgeFade
                    opacity: Math.max(0, Math.min(1, view.contentY / Theme.settingsEdgeRamp))
                    visible: !glass.visible && !Theme.paper && opacity > 0.004

                    gradient: Gradient {
                        GradientStop { position: 0; color: Theme.settingsBg }
                        GradientStop { position: 0.14; color: Theme.settingsBg }
                        GradientStop { position: 0.355; color: scrollFade.bg(0.844) }
                        GradientStop { position: 0.57; color: scrollFade.bg(0.5) }
                        GradientStop { position: 0.785; color: scrollFade.bg(0.156) }
                        GradientStop { position: 1; color: scrollFade.bg(0) }
                    }
                }

                Rectangle {
                    y: parent.height - height
                    width: parent.width
                    height: Theme.settingsEdgeFade
                    opacity: Math.max(0, Math.min(1, (view.contentHeight - view.height - view.contentY) / Theme.settingsEdgeRamp))
                    visible: !glass.visible && !Theme.paper && opacity > 0.004

                    gradient: Gradient {
                        GradientStop { position: 0; color: scrollFade.bg(0) }
                        GradientStop { position: 0.215; color: scrollFade.bg(0.156) }
                        GradientStop { position: 0.43; color: scrollFade.bg(0.5) }
                        GradientStop { position: 0.645; color: scrollFade.bg(0.844) }
                        GradientStop { position: 0.86; color: Theme.settingsBg }
                        GradientStop { position: 1; color: Theme.settingsBg }
                    }
                }
            }
        }
    }
}
