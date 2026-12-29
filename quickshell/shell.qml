import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core
import qs.features.audio
import qs.features.lock
import qs.features.screenshot
import qs.features.settings
import qs.features.usb
import qs.pill

Scope {
    readonly property bool probing: Probe.on

    Variants {
        model: Theme.shellScreens

        Scope {
            required property var modelData

            PanelWindow {
                screen: modelData
                visible: Cfg.ready
                anchors {
                    top: true
                    left: true
                    right: true
                }
                readonly property int reserve: pill.hidden && Theme.barFreesZone ? 0 : Theme.zone
                implicitHeight: 1
                exclusionMode: ExclusionMode.Normal
                exclusiveZone: reserve
                aboveWindows: false
                color: "transparent"
                mask: Region {}
            }

            PanelWindow {
                id: win
                readonly property bool covered: Compositor.fullscreenOn(modelData.name)
                readonly property bool modal: Locker.covering || !covered && Modal.base !== "" && Modal.base !== "settings"
                property var pillMask: Region { item: pill.hitTarget }
                property var openMask: Region { width: win.width; height: win.height }
                property var tuckMask: Region {}

                screen: modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                mask: modal ? openMask : covered || pill.tucking ? tuckMask : pillMask
                WlrLayershell.keyboardFocus: modal ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                LockWall {
                    id: lockWall
                    visible: Locker.covering
                    t: Locker.fade
                }

                Clock {
                    id: lockClock
                    visible: Locker.covering
                    t: Locker.t
                    move: Locker.move
                    from: pill.lockClockSeen
                    fromInk: Theme.wide || pill.idleClock
                    to: Qt.point(win.width / 2, win.height / 2 + Theme.lockerClockOffsetY)
                    wall: lockWall.glass
                    text: Theme.clockText(pill.clockNow)
                }

                Pill {
                    id: pill
                    covered: win.covered
                    lockShift: Locker.covering ? Qt.point(lockClock.cx - pill.lockClockSeen.x, lockClock.cy - pill.lockClockSeen.y) : Qt.point(0, 0)
                    lockScale: Locker.covering ? lockClock.size / lockClock.fromPx : 1
                }

                Item {
                    id: lockKeys
                    Keys.onPressed: e => {
                        Locker.key(e)
                        e.accepted = true
                    }

                    Connections {
                        target: Locker
                        function onCoveringChanged() {
                            if (Locker.covering)
                                lockKeys.forceActiveFocus()
                        }
                    }
                }

                Loader {
                    anchors.fill: parent
                    active: Locker.preview && Locker.phase === "locked"
                    sourceComponent: LockStage {}
                }
            }
        }
    }

    Variants {
        model: Theme.shellScreens

        Scope {
            required property var modelData

            PanelWindow {
                id: setWin

                screen: modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                mask: Settings.open ? openMask : closedMask
                WlrLayershell.layer: WlrLayer.Top
                WlrLayershell.namespace: "quickshell-settings"
                WlrLayershell.keyboardFocus: Settings.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

                property var openMask: Region { width: setWin.width; height: setWin.height }
                property var closedMask: Region {}

                Item {
                    anchors.fill: parent

                    TapHandler {
                        enabled: Settings.open
                        onTapped: p => {
                            const point = settingsPopup.mapFromItem(parent, p.position)
                            if (!settingsPopup.contains(point))
                                Modal.dismiss()
                        }
                    }

                    SettingsWindow { id: settingsPopup }
                }
            }
        }
    }

    Variants {
        model: Quickshell.screens.filter(s => !Theme.shellScreens.includes(s))

        PanelWindow {
            id: away
            required property var modelData
            readonly property bool open: Modal.base !== ""
            property var openMask: Region { width: away.width; height: away.height }
            property var closedMask: Region {}

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: open ? openMask : closedMask
            WlrLayershell.namespace: "quickshell-away"

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: Modal.dismiss()
            }
        }
    }

    LockSession {}

    Usb {}

    Output {}

    RegionPicker {}
    TargetPicker {}
}
