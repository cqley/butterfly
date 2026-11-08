pragma Singleton
import qs.core
import qs.features.notifications
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool open: false
    property bool enabled: true
    property string active: ""
    property string error: ""
    property string asking: ""
    property var list: []
    property bool busy: false
    property bool toggling: false
    property string pending: ""
    property string phase: ""
    property string target: ""
    property string activeConnection: ""
    property bool canceling: false
    property bool sent: false
    property string secret: ""
    property bool timedOut: false
    property bool watch: false
    property bool askLocked: false
    property bool resolved: false
    property var order: []
    property bool hw: true
    property bool device: true
    property bool wantPower: false
    property bool probed: false

    readonly property bool available: hw && device

    readonly property string title: {
        if (!available)
            return "wifi not available"
        if (!enabled)
            return "wifi off"
        if (asking !== "")
            return asking
        if (phase === "connecting")
            return "connecting…"
        if (phase === "disconnecting")
            return "disconnecting…"
        if (active !== "")
            return active
        return "network"
    }

    property bool watchLink: false
    property bool pinLink: false
    readonly property bool liveLink: root.watchLink || root.pinLink
    property real link: -1
    readonly property bool linkKnown: root.link >= 0

    readonly property int bars: {
        if (root.linkKnown)
            return root.link <= 0 ? 0 : Math.max(1, Math.round(root.link * Theme.sigBars))
        if (!root.available || !root.enabled || root.active === "")
            return 0
        for (const n of root.list)
            if (n.active)
                return Math.max(1, Math.round(n.signal * Theme.sigBars))
        return Theme.sigBars
    }

    function linkText() {
        return root.linkKnown ? " · signal " + Math.round(root.link * 100) + "%" : " · signal unknown"
    }

    function parseLink(text) {
        const lines = String(text || "").split("\n")
        for (let i = 2; i < lines.length; i++) {
            const row = lines[i].trim()
            if (row === "" || row.indexOf(":") < 0)
                continue
            const p = row.split(/\s+/)
            if (p.length < 3)
                continue
            const q = parseFloat(p[2])
            if (!isFinite(q))
                continue
            return Math.max(0, Math.min(1, q / Theme.netLinkMax))
        }
        return -1
    }

    FileView {
        id: linkFile
        path: "/proc/net/wireless"
        onLoaded: root.link = root.parseLink(text())
        onLoadFailed: root.link = -1
    }

    Timer {
        interval: root.watchLink ? Theme.netLinkPoll : Theme.netLinkIdlePoll
        repeat: true
        running: root.liveLink
        triggeredOnStart: true
        onTriggered: linkFile.reload()
    }

    function startWatching() {
        poll.restart()
        monitor.running = true
    }

    function stopWatching() {
        poll.stop()
        coalesce.stop()
        monitor.running = false
    }

    Component.onCompleted: {
        Modal.register("net", root)
        probe()
    }

    onOpenChanged: if (open) {
        Modal.claim("net")
        probe()
        asking = ""
        error = ""
        if (!busy) {
            pending = ""
            phase = ""
        }
        order = []
        refresh()
        if (enabled)
            rescan.running = true
        startWatching()
    } else {
        if (!watch)
            stopWatching()
        if (asking !== "")
            cancelAsk()
        error = ""
        if (!busy) {
            pending = ""
            phase = ""
        }
    }

    onActiveChanged: {
        if (!resolved && busy && phase === "connecting" && target !== "" && active === target)
            finish(target)
        else if (watch && active !== "") {
            watch = false
            Notifs.pushSystem("connected", active, true, "net")
        }
    }

    function finish(name) {
        resolved = true
        kill.stop()
        if (up.running)
            up.signal(15)
        busy = false
        watch = false
        sent = false
        askLocked = false
        asking = ""
        error = ""
        target = ""
        pending = ""
        phase = ""
        settle.restart()
        Notifs.pushSystem("connected", name, true, "net")
        open = false
    }

    function needsSecret(err) {
        const t = err.toLowerCase()
        if (t === "")
            return false
        if (t.indexOf("connection activated") >= 0 || t.indexOf("successfully") >= 0)
            return false
        return t.indexOf("secrets were required") >= 0 || t.indexOf("no secrets provided") >= 0 || t.indexOf("802-11-wireless-security.psk") >= 0 || t.indexOf("password") >= 0 || t.indexOf("passphrase") >= 0 || t.indexOf("secret") >= 0
    }

    onWatchChanged: if (watch) {
        watchEnd.restart()
        startWatching()
    } else if (!open)
        stopWatching()

    function refresh() {
        if (toggling)
            return
        if (!radio.running)
            radio.running = true
        if (!activeCon.running)
            activeCon.running = true
    }

    function probe() {
        if (!devs.running)
            devs.running = true
    }

    function clearConnectionState() {
        list = []
        order = []
        active = ""
        activeConnection = ""
        pending = ""
        phase = ""
    }

    function setRadio(on) {
        if (toggling || busy)
            return
        toggling = true
        enabled = on
        watch = on
        if (!on)
            clearConnectionState()
        radioSet.command = ["nmcli", "radio", "wifi", on ? "on" : "off"]
        radioSet.running = true
    }

    function requestPower() {
        if (wantPower || toggling || busy)
            return
        wantPower = true
        probed = false
        powerGuard.restart()
        probe()
    }

    function applyPower() {
        if (!wantPower)
            return
        powerGuard.stop()
        wantPower = false
        if (!available) {
            Notifs.pushSystem("wifi unavailable", hw ? "no wifi device" : "blocked by hardware", false, "net", true)
            return
        }
        setRadio(!enabled)
    }

    function afterRadio() {
        if (wantPower && probed)
            applyPower()
    }

    function pick(item) {
        if (!item || busy || toggling || up.running)
            return
        watch = false
        error = ""
        if (item.active) {
            if (!item.connection) {
                refresh()
                return
            }
            busy = true
            pending = item.ssid
            phase = "disconnecting"
            down.command = ["nmcli", "connection", "down", "id", item.connection]
            down.running = true
            return
        }
        if (asking === item.ssid)
            return
        busy = true
        pending = item.ssid
        phase = "connecting"
        asking = ""
        target = item.ssid
        askLocked = !!item.locked
        resolved = false
        sent = false
        root.secret = ""
        up.stdinEnabled = false
        up.command = ["nmcli", "device", "wifi", "connect", item.ssid]
        up.running = true
    }

    function submitPsk(psk) {
        if (asking === "" || psk === "" || busy || up.running)
            return
        error = ""
        busy = true
        pending = asking
        phase = "connecting"
        target = asking
        asking = ""
        resolved = false
        sent = true
        root.secret = psk
        up.stdinEnabled = true
        up.command = ["nmcli", "--ask", "device", "wifi", "connect", target]
        up.running = true
    }

    function cancelAsk() {
        canceling = up.running
        sent = false
        if (up.running) {
            up.signal(15)
            kill.restart()
        }
        asking = ""
        error = ""
        busy = false
        target = ""
        pending = ""
        phase = ""
    }

    function stopConnect() {
        const live = phase === "connecting"
        cancelAsk()
        if (live && !halt.running)
            halt.running = true
    }

    function clearPhase() {
        pending = ""
        phase = ""
    }

    function fields(line) {
        const out = [""]
        for (let i = 0; i < line.length; i++) {
            const c = line[i]
            if (c === "\\" && i + 1 < line.length)
                out[out.length - 1] += line[++i]
            else if (c === ":")
                out.push("")
            else
                out[out.length - 1] += c
        }
        return out
    }

    function rank(a, b) {
        if (a.active !== b.active)
            return a.active ? -1 : 1
        return b.signal - a.signal
    }

    function parseWifi(text) {
        const best = Object.create(null)
        const lines = text.trim().split("\n")
        let cur = ""
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i]
            if (line === "")
                continue
            const p = fields(line)
            if (p.length < 4)
                continue
            const ssid = p[2]
            if (ssid === "" || ssid === "--")
                continue
            const active = p[0] === "yes"
            const sig = Math.max(0, Math.min(100, parseInt(p[1]) || 0)) / 100
            const sec = p[3]
            if (active)
                cur = ssid
            const prev = best[ssid]
            if (prev && !(active && !prev.active) && !(active === prev.active && sig > prev.signal))
                continue
            best[ssid] = {
                ssid: ssid,
                signal: sig,
                active: active,
                connection: active ? root.activeConnection : ssid,
                locked: sec !== "" && sec !== "--" && sec.toLowerCase().indexOf("open") < 0,
                security: sec
            }
        }
        if (asking !== "" && !best[asking]) {
            for (let i = 0; i < list.length; i++) {
                if (list[i].ssid === asking) {
                    best[asking] = list[i]
                    break
                }
            }
        }
        const result = Theme.stableReorder(Object.values(best), order, r => r.ssid, rank)
        const out = result.items
        order = result.order
        list = out
        active = cur
        if (out.length > 0)
            device = true
    }

    Process {
        id: radioSet
        onExited: code => {
            root.toggling = false
            if (code !== 0) {
                root.watch = false
                Notifs.pushSystem(root.enabled ? "couldn't turn wifi on" : "couldn't turn wifi off", "", false, "net", true)
            } else if (!root.open)
                Notifs.pushSystem(root.enabled ? "wifi on" : "wifi off", "", root.enabled, "net")
            root.refresh()
        }
    }

    Process {
        id: devs
        command: ["nmcli", "-t", "-f", "TYPE", "device", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                let found = false
                for (let i = 0; i < lines.length; i++)
                    if (lines[i].trim() === "wifi")
                        found = true
                root.device = found
                root.probed = true
                if (root.wantPower && !radio.running)
                    radio.running = true
            }
        }
    }

    Timer {
        id: powerGuard
        interval: Theme.netProbe
        onTriggered: {
            if (!root.probed) {
                root.device = false
                root.probed = true
            }
            root.applyPower()
        }
    }

    Process {
        id: radio
        command: ["nmcli", "-t", "-f", "WIFI-HW,WIFI", "radio"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = root.fields(text.trim().toLowerCase())
                if (p.length >= 2) {
                    root.hw = p[0] === "enabled"
                    if (!root.toggling) {
                        root.enabled = p[1] === "enabled"
                        if (!root.enabled)
                            root.clearConnectionState()
                    }
                }
                root.afterRadio()
            }
        }
    }

    Process {
        id: activeCon
        command: ["nmcli", "-t", "-f", "NAME,TYPE,DEVICE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                root.activeConnection = ""
                for (let i = 0; i < lines.length; i++) {
                    if (lines[i] === "")
                        continue
                    const p = root.fields(lines[i])
                    if (p.length < 3 || p[1] !== "802-11-wireless")
                        continue
                    root.activeConnection = p[0]
                    break
                }
                if (root.enabled)
                    scan.running = true
            }
        }
    }

    Process {
        id: scan
        command: ["nmcli", "-t", "-f", "ACTIVE,SIGNAL,SSID,SECURITY", "device", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.enabled)
                    root.parseWifi(text)
                else {
                    root.list = []
                    root.active = ""
                }
            }
        }
    }

    Process {
        id: rescan
        command: ["nmcli", "device", "wifi", "rescan"]
        onExited: late.restart()
    }

    Process {
        id: monitor
        running: false
        command: ["nmcli", "monitor"]
        stdout: SplitParser {
            onRead: coalesce.restart()
        }
        onExited: if (root.open || root.watch) monitorRestart.restart()
    }

    Timer {
        id: coalesce
        interval: Theme.netCoalesce
        onTriggered: root.refresh()
    }

    Timer {
        id: monitorRestart
        interval: Theme.netMonitorRestart
        onTriggered: if (root.open || root.watch) monitor.running = true
    }

    Timer {
        id: late
        interval: Theme.netRescanWait
        onTriggered: if (root.open) root.refresh()
    }

    Process {
        id: up
        stderr: StdioCollector {}
        onStarted: {
            if (root.secret === "")
                return
            up.write(root.secret + "\n")
            root.secret = ""
            up.stdinEnabled = false
        }
        onExited: code => {
            root.secret = ""
            kill.stop()
            if (root.resolved) {
                root.canceling = false
                root.timedOut = false
                root.sent = false
                root.busy = false
                return
            }
            const canceled = root.canceling
            const timedOut = root.timedOut
            const wasSent = root.sent
            const name = root.target
            root.canceling = false
            root.timedOut = false
            root.sent = false
            root.busy = false
            if (canceled)
                return
            if (code === 0) {
                root.asking = ""
                root.error = ""
                root.target = ""
                root.phase = ""
                root.refresh()
                settle.restart()
                Notifs.pushSystem("connected", name, true, "net")
                root.open = false
                return
            }
            if (!timedOut && root.needsSecret(stderr.text) && root.askLocked) {
                root.asking = root.target
                root.phase = ""
                if (wasSent) {
                    root.error = "wrong password"
                    forget.command = ["nmcli", "connection", "delete", "id", root.target]
                    forget.running = true
                }
            }
            if (root.asking === "") {
                root.target = ""
                root.phase = ""
                root.pending = ""
                Notifs.pushSystem("can't connect", timedOut ? name + " · timed out" : name, false, "net", true)
                root.open = false
            }
            root.refresh()
        }
    }

    Process {
        id: forget
    }

    Process {
        id: halt
        command: ["sh", "-c", "nmcli -t -f UUID,TYPE,STATE connection show --active | awk -F: '$2 == \"802-11-wireless\" && $3 == \"activating\" { print $1 }' | xargs -r -n1 nmcli connection down uuid"]
        onExited: root.refresh()
    }

    Process {
        id: down
        onExited: code => {
            const name = root.pending
            root.busy = false
            root.phase = ""
            root.pending = ""
            if (code !== 0)
                Notifs.pushSystem("couldn't disconnect", name, false, "net", true)
            root.refresh()
        }
    }

    Timer {
        id: guard
        interval: Theme.netTimeout
        running: up.running
        onTriggered: {
            if (up.running) {
                root.timedOut = true
                up.signal(15)
                kill.restart()
            }
        }
    }

    Timer {
        id: kill
        interval: Theme.netKill
        onTriggered: {
            if (up.running)
                up.signal(9)
            root.canceling = false
            root.timedOut = false
            root.sent = false
            root.busy = false
            root.target = ""
            root.pending = ""
            root.phase = ""
            root.refresh()
        }
    }

    Timer {
        id: settle
        interval: Theme.netSettle
        onTriggered: {
            if (!root.busy)
                root.clearPhase()
            root.refresh()
        }
    }

    Timer {
        id: watchEnd
        interval: Theme.netTimeout
        onTriggered: root.watch = false
    }

    Timer {
        id: poll
        interval: root.phase === "connecting" ? Theme.netVerify : root.busy ? Theme.netPollBusy : Theme.netPoll
        repeat: true
        onTriggered: root.refresh()
    }

    function report() {
        if (!root.available)
            return "no wifi"
        if (!root.enabled)
            return "wifi off"
        if (root.phase !== "")
            return root.phase + " " + root.pending
        if (root.active !== "")
            return "connected " + root.active + root.linkText()
        return "idle" + root.linkText()
    }

    IpcHandler {
        target: "network"
        function toggle(): void { root.open = !root.open }
        function power(): void { root.requestPower() }

        function indicator(): string {
            const on = !Theme.wifiOn
            Cfg.set("wifiOn", on)
            Cfg.flush()
            return on ? "shown" : "hidden"
        }

        function status(): string { return (root.open ? "open" : "closed") + " · " + root.report() }
    }
}

