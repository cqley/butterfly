pragma Singleton
import qs.core
import qs.ui
import qs.features.notifications
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth

Menu {
    id: root
    name: "bluetooth"
    ipc: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: available && adapter.enabled
    readonly property bool blocked: available && adapter.state === BluetoothAdapterState.Blocked
    readonly property bool linked: enabled && items.some(d => d.connected)
    property bool powering: false
    property var connecting: null
    property bool seen: false
    property string failed: ""
    property string failText: ""

    readonly property string title: {
        if (!available)
            return "bluetooth not available"
        if (blocked)
            return "bluetooth blocked"
        if (adapter.state === BluetoothAdapterState.Enabling)
            return "turning on…"
        if (adapter.state === BluetoothAdapterState.Disabling)
            return "turning off…"
        if (!enabled)
            return "bluetooth off"
        return adapter.name || "bluetooth"
    }

    function cmp(a, b) {
        if (a.connected !== b.connected)
            return a.connected ? -1 : 1
        if (a.paired !== b.paired)
            return a.paired ? -1 : 1
        return displayName(a).localeCompare(displayName(b))
    }

    function named(d) {
        if (!d)
            return false
        if (d.name && d.name !== "" && d.name !== d.address)
            return true
        return !!d.deviceName && d.deviceName !== "" && d.deviceName !== d.address
    }

    function displayName(d) {
        if (!d)
            return ""
        if (named(d))
            return d.name
        if (d.deviceName && d.deviceName !== d.address)
            return d.deviceName
        return "unknown device"
    }

    property var order: []
    property var items: []

    function rebuild() {
        if (!available) {
            items = []
            return
        }
        const devs = [...adapter.devices.values].filter(d => d.paired || d.connected || named(d))
        const result = Theme.stableReorder(devs, order, d => d.address, cmp)
        order = result.order
        items = result.items
    }

    Component.onCompleted: rebuild()

    Connections {
        target: root.available ? root.adapter.devices : null
        function onValuesChanged() { root.rebuild() }
    }

    Instantiator {
        model: root.available ? root.adapter.devices : null

        delegate: Connections {
            required property var modelData
            target: modelData
            function onNameChanged() { Qt.callLater(root.rebuild) }
            function onDeviceNameChanged() { Qt.callLater(root.rebuild) }
            function onPairedChanged() {
                Qt.callLater(root.rebuild)
                if (modelData.paired && root.connecting === modelData)
                    root.follow(modelData)
            }
            function onPairingChanged() {
                const d = modelData
                if (!d.pairing && root.connecting === d)
                    Qt.callLater(() => {
                        if (root.connecting === d && !d.paired && !d.pairing)
                            root.fail(d, "couldn't pair")
                    })
            }
            function onStateChanged() {
                if (root.connecting !== modelData)
                    return
                if (modelData.state === BluetoothDeviceState.Connecting)
                    root.seen = true
                else if (modelData.state === BluetoothDeviceState.Disconnected && root.seen && !modelData.pairing)
                    root.fail(modelData, "couldn't connect")
            }
            function onConnectedChanged() {
                Qt.callLater(root.rebuild)
                if (modelData.connected && root.connecting === modelData)
                    root.settle()
                root.announce(modelData)
            }
        }
    }

    Connections {
        target: root.available ? root.adapter : null
        function onStateChanged() { root.settlePower() }
        function onEnabledChanged() {
            root.settlePower()
            root.syncScan()
        }
    }

    function syncScan() {
        if (!available || !enabled)
            return
        const want = open && !busy
        if (adapter.discovering !== want)
            adapter.discovering = want
    }

    function settlePower() {
        if (!available)
            return
        if (adapter.state === BluetoothAdapterState.Enabling || adapter.state === BluetoothAdapterState.Disabling)
            return
        powerSettle.stop()
        powering = false
        syncScan()
    }

    Timer {
        id: powerSettle
        interval: Theme.btPowerSettle
        onTriggered: {
            root.powering = false
            root.syncScan()
        }
    }

    readonly property bool busy: connecting !== null || items.some(d =>
        d.state === BluetoothDeviceState.Connecting ||
        d.state === BluetoothDeviceState.Disconnecting ||
        d.pairing)

    onBusyChanged: syncScan()

    Timer {
        id: connectTimeout
        interval: Theme.btTimeout
        onTriggered: {
            const d = root.connecting
            if (!d)
                return
            if (d.pairing)
                d.cancelPair()
            else if (d.state === BluetoothDeviceState.Connecting)
                d.disconnect()
            root.fail(d, d.paired ? "couldn't connect" : "couldn't pair")
        }
    }

    onOpenChanged: {
        if (open) {
            order = []
            rebuild()
        }
        syncScan()
    }

    function toggleAdapter() {
        if (!available || blocked || powering)
            return
        const on = !adapter.enabled
        powering = true
        powerSettle.restart()
        adapter.enabled = on
        if (!open)
            Notifs.pushSystem(on ? "bluetooth on" : "bluetooth off", "", on, "bluetooth")
    }

    function statusOf(d) {
        if (!d)
            return ""
        if (root.failed === d.address)
            return root.failText
        if (d.state === BluetoothDeviceState.Connecting)
            return "connecting…"
        if (d.state === BluetoothDeviceState.Disconnecting)
            return "disconnecting…"
        if (d.pairing)
            return "pairing…"
        if (root.connecting === d)
            return d.paired ? "connecting…" : "pairing…"
        return ""
    }

    function pick(d) {
        if (!d || busy)
            return
        failed = ""
        if (d.connected) {
            d.disconnect()
            return
        }
        if (available)
            adapter.discovering = false
        connecting = d
        seen = false
        connectTimeout.restart()
        if (d.paired)
            follow(d)
        else
            d.pair()
    }

    function follow(d) {
        if (!d.trusted)
            d.trusted = true
        seen = false
        connectTimeout.restart()
        d.connect()
    }

    function settle() {
        connecting = null
        seen = false
        connectTimeout.stop()
        syncScan()
    }

    function fail(d, text) {
        if (root.connecting !== d)
            return
        settle()
        failed = d.address
        failText = text
        failClear.restart()
        if (!open)
            Notifs.pushSystem(text, displayName(d), false, "bluetooth", true)
    }

    function forget(d) {
        if (!d || busy || !d.paired)
            return
        failed = ""
        d.forget()
    }

    Timer {
        id: failClear
        interval: Theme.btFailHold
        onTriggered: root.failed = ""
    }

    property var pendingConnects: []

    Timer {
        id: connectNotifyDelay
        interval: Theme.btBatteryWait
        onTriggered: {
            if (root.pendingConnects.length === 0)
                return
            const d = root.pendingConnects.shift()
            if (d && d.connected && !root.open) {
                const name = root.displayName(d)
                const level = d.batteryAvailable ? d.battery : -1
                Notifs.pushSystem("connected", name, true, "bluetooth", false, level)
            }
            if (root.pendingConnects.length > 0)
                connectNotifyDelay.restart()
        }
    }

    function announce(d) {
        if (root.open)
            return
        if (d.connected) {
            root.pendingConnects.push(d)
            if (!connectNotifyDelay.running)
                connectNotifyDelay.restart()
        } else if (!root.powering && root.enabled) {
            Notifs.pushSystem("disconnected", root.displayName(d), false, "bluetooth")
        }
    }

    function report() {
        if (!root.available)
            return "no adapter"
        if (root.blocked)
            return "blocked"
        return root.enabled ? "on" : "off"
    }

    IpcHandler {
        target: "bluetooth"
        function toggle(): void { root.open = !root.open }
        function power(): void {
            if (!root.available) {
                Notifs.pushSystem("bluetooth unavailable", "no adapter found", false, "bluetooth", true)
                return
            }
            if (root.blocked) {
                Notifs.pushSystem("bluetooth unavailable", "blocked by hardware", false, "bluetooth", true)
                return
            }
            root.toggleAdapter()
        }
        function status(): string { return root.status() }
    }
}
