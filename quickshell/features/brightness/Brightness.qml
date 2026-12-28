pragma Singleton
import qs.core
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool scanned: false
    property int screenCount: 0
    property bool probed: false
    property bool backlit: false
    property bool calm: true
    property bool hold: false
    property int fetchBus: 0
    property var queue: []
    property int unwritten: 0
    property alias devices: devs

    readonly property int count: devs.count

    Component.onCompleted: refresh()
    onCalmChanged: calm ? quiet.restart() : quiet.stop()
    onHoldChanged: if (!hold) quiet.restart()

    Connections {
        target: Quickshell
        function onScreensChanged() { root.refresh() }
    }

    ListModel { id: devs }

    function clamp(v) {
        return Math.max(0, Math.min(1, v))
    }

    function find(kind, bus) {
        for (let i = 0; i < devs.count; i++)
            if (devs.get(i).kind === kind && devs.get(i).bus === bus)
                return i
        return -1
    }

    function enqueue(bus) {
        if (queue.indexOf(bus) < 0 && !(fetch.live && fetchBus === bus))
            queue.push(bus)
    }

    function writer(i) {
        return i >= 0 && i < writers.count ? writers.objectAt(i) : null
    }

    function held(i) {
        const w = writer(i)
        return w !== null && w.active
    }

    function home() {
        const want = Theme.screen.toLowerCase()
        for (let i = 0; i < devs.count; i++)
            if (devs.get(i).label === want)
                return i
        return 0
    }

    function reread() {
        for (let i = 0; i < devs.count; i++) {
            const d = devs.get(i)
            if (d.kind === "ddc" && !held(i))
                enqueue(d.bus)
        }
        pump()
    }

    function refresh() {
        if (!scanned || count === 0 || screenCount !== Quickshell.screens.length)
            settle.restart()
        else
            rest.restart()
        if (!probed || backlit)
            probe.launch()
    }

    function set(i, v) {
        if (i < 0 || i >= devs.count || !devs.get(i).ready)
            return
        const next = Math.max(Theme.brightMin / 100, clamp(v))
        if (next === devs.get(i).value)
            return
        devs.setProperty(i, "value", next)
        const w = writer(i)
        if (w !== null)
            w.push(next)
    }

    function nudge(i, d) {
        if (i >= 0 && i < devs.count)
            set(i, (Math.round(devs.get(i).value * 100) + d) / 100)
    }

    function step(d) {
        const before = []
        for (let i = 0; i < devs.count; i++)
            before.push(devs.get(i).value)
        for (let i = 0; i < devs.count; i++)
            nudge(i, d)
        const changed = before.filter((v, i) => v !== devs.get(i).value).length
        if (changed === 0 || Osd.open) {
            flash()
            return
        }
        unwritten = changed
        flashWait.restart()
    }

    function flash() {
        flashWait.stop()
        unwritten = 0
        const i = home()
        if (i >= devs.count || !devs.get(i).ready)
            return
        Osd.bright = devs.get(i).value
        Osd.flash("brightness")
    }

    function pump() {
        if (!calm || fetch.live || queue.length === 0)
            return
        const next = find("ddc", queue[0])
        if (hold && next >= 0 && devs.get(next).ready)
            return
        fetchBus = queue.shift()
        fetch.launch()
    }

    function onProbe(text) {
        const p = text.trim().split("\n")[0].split(",")
        probed = true
        backlit = p.length >= 5
        const i = find("backlight", 0)
        if (!backlit) {
            if (i >= 0)
                devs.remove(i)
            return
        }
        const v = clamp(parseInt(p[3]) / 100)
        if (i < 0)
            devs.insert(0, { kind: "backlight", bus: 0, label: "internal", value: v, vcpMax: 100, ready: true })
        else if (!held(i))
            devs.setProperty(i, "value", v)
    }

    function place(label) {
        const all = Quickshell.screens
        for (let i = 0; i < all.length; i++)
            if (all[i].name.toLowerCase() === label)
                return all[i].x
        return 1e9
    }

    function onScan(text) {
        const lines = text.split("\n")
        const found = []
        let blk = null
        for (let i = 0; i < lines.length; i++) {
            const d = lines[i].match(/^Display (\d+)/)
            if (d || /^(Invalid|Busy) display/.test(lines[i])) {
                if (blk && blk.bus >= 0)
                    found.push(blk)
                blk = d ? { bus: -1, label: "display " + d[1] } : null
                continue
            }
            if (!blk)
                continue
            const b = lines[i].match(/I2C bus:\s+\/dev\/i2c-(\d+)/)
            if (b) {
                blk.bus = parseInt(b[1])
                continue
            }
            const c = lines[i].match(/DRM[ _]connector:\s+card\d+-(\S+)/)
            if (c)
                blk.label = c[1].toLowerCase()
        }
        if (blk && blk.bus >= 0)
            found.push(blk)
        found.sort((a, b) => place(a.label) - place(b.label))
        for (let i = devs.count - 1; i >= 0; i--)
            if (devs.get(i).kind === "ddc" && !found.some(f => f.bus === devs.get(i).bus))
                devs.remove(i)
        for (let i = 0; i < found.length; i++) {
            const at = find("ddc", found[i].bus)
            if (at >= 0) {
                if (!devs.get(at).ready)
                    enqueue(found[i].bus)
                continue
            }
            devs.append({ kind: "ddc", bus: found[i].bus, label: found[i].label, value: 0, vcpMax: 100, ready: false })
            enqueue(found[i].bus)
        }
        scanned = true
        screenCount = Quickshell.screens.length
        pump()
    }

    function onFetch(text) {
        const i = find("ddc", fetchBus)
        const m = text.match(/VCP 10 C (\d+) (\d+)/)
        if (i >= 0 && m && !held(i)) {
            const max = Math.max(1, parseInt(m[2]))
            devs.setProperty(i, "vcpMax", max)
            devs.setProperty(i, "value", clamp(parseInt(m[1]) / max))
            devs.setProperty(i, "ready", true)
        }
        pump()
    }

    function onSettled(kind, bus, ok) {
        if (unwritten > 0 && --unwritten === 0)
            flash()
        if (ok) {
            rest.restart()
            return
        }
        if (kind !== "ddc") {
            probe.launch()
            return
        }
        const i = find(kind, bus)
        if (i >= 0)
            devs.setProperty(i, "ready", false)
        scanned = false
        settle.restart()
    }

    Instantiator {
        id: writers
        model: devs

        delegate: Writer {
            onSettled: ok => root.onSettled(kind, bus, ok)
        }
    }

    IpcHandler {
        target: "brightness"
        function up(): void { root.step(Theme.mixerStep) }
        function down(): void { root.step(-Theme.mixerStep) }
    }

    Timer {
        id: flashWait
        interval: Theme.osdWriteMax
        onTriggered: root.flash()
    }

    Timer {
        id: quiet
        interval: Theme.brightSettle
        onTriggered: root.pump()
    }

    Timer {
        id: rest
        interval: Theme.brightSettle
        onTriggered: root.reread()
    }

    Timer {
        id: settle
        interval: Theme.speed
        onTriggered: {
            if (!root.calm)
                settle.restart()
            else if (!root.scanned || root.count === 0 || root.screenCount !== Quickshell.screens.length)
                scan.launch()
            else
                root.pump()
        }
    }

    Job {
        id: probe
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector { id: probeOut }
        onDone: (code, why) => root.onProbe(why === "" ? probeOut.text : "")
    }

    Job {
        id: scan
        command: ["ddcutil", "detect"]
        stdout: StdioCollector { id: scanOut }
        onDone: (code, why) => root.onScan(why === "" ? scanOut.text : "")
    }

    Job {
        id: fetch
        command: ["ddcutil", "--bus", String(root.fetchBus), "--skip-ddc-checks", "getvcp", "10", "--brief"]
        stdout: StdioCollector { id: fetchOut }
        onDone: (code, why) => root.onFetch(why === "" ? fetchOut.text : "")
    }
}
