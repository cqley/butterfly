pragma Singleton
import qs.core
import qs.ui
import QtQuick
import Quickshell
import Quickshell.Io

Menu {
    id: root
    name: "launcher"
    property var counts: Object.create(null)
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property var catalog: apps.map(a => ({
        id: String(a.id || a.name || ""),
        app: a,
        name: String(a.name || ""),
        genericName: String(a.genericName || ""),
        comment: String(a.comment || ""),
        keywords: Array.isArray(a.keywords) ? a.keywords.map(String) : [],
        iconName: String(a.icon || "")
    }))

    function bump(id) {
        if (!id)
            return
        const c = Object.assign(Object.create(null), counts)
        c[id] = (Number(c[id]) || 0) + 1
        counts = c
        store.setText(JSON.stringify(c))
    }

    function fuzzy(n, s) {
        let j = 0
        for (let i = 0; i < n.length && j < s.length; i++)
            if (n[i] === s[j]) j++
        return j === s.length
    }

    function find(q) {
        const s = String(q || "").trim().toLowerCase()
        const c = a => Number(root.counts[a.id]) || 0
        const byName = (a, b) => a.name.localeCompare(b.name)
        const apps = root.catalog
        if (!s) {
            const top = apps.filter(a => c(a) > 0).sort((a, b) => c(b) - c(a) || byName(a, b)).slice(0, Theme.rows)
            return top.concat(apps.filter(a => !top.includes(a)).sort(byName))
        }
        const hits = []
        for (const a of apps) {
            const n = a.name.toLowerCase()
            const i = n.indexOf(s)
            const generic = a.genericName.toLowerCase()
            const keywords = a.keywords.join(" ").toLowerCase()
            const haystack = generic + " " + keywords
            const k = i === 0 ? 0 : n.includes(" " + s) ? 1 : i > 0 ? 2 : haystack.includes(s) ? 3 : fuzzy(n, s) ? 4 : -1
            if (k >= 0) hits.push({ a, k })
        }
        return hits.sort((x, y) => x.k - y.k || c(y.a) - c(x.a) || x.a.name.length - y.a.name.length || byName(x.a, y.a)).map(h => h.a)
    }

    function run(item) {
        const a = item ? item.app : null
        if (!a) return
        root.bump(item.id)
        if (a.runInTerminal && a.command && a.command.length) Quickshell.execDetached({ command: Theme.terminal.concat(Array.from(a.command)), workingDirectory: a.workingDirectory || "" })
        else a.execute()
        root.open = false
    }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", Quickshell.stateDir])
        try {
            const parsed = JSON.parse(store.text())
            counts = parsed && typeof parsed === "object" && !Array.isArray(parsed)
                ? Object.assign(Object.create(null), parsed)
                : Object.create(null)
        } catch (e) {
            counts = Object.create(null)
        }
    }

    FileView {
        id: store
        path: Quickshell.statePath("launcher.json")
        blockLoading: true
        printErrors: false
    }
}
