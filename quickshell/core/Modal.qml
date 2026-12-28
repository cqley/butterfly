pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var registry: ({})
    property bool busy: false
    property string pending: ""
    property bool sealed: false
    readonly property string base: Object.keys(registry).find(k => k !== "osd" && !!registry[k] && registry[k].open) || ""
    readonly property string which: Osd.open ? "osd" : base
    readonly property bool any: which !== ""

    function register(name, owner) {
        const next = Object.assign({}, registry)
        next[name] = owner
        registry = next
    }

    function all() {
        const out = {}
        for (const k in registry)
            if (k !== "polkit") out[k] = registry[k]
        return out
    }

    function close(except) {
        const m = all()
        for (const k in m)
            if (k !== except) m[k].open = false
    }

    function dismiss() {
        const p = registry.polkit
        if (p && p.open)
            p.cancel()
        root.pending = ""
        close("")
    }

    function claim(name) {
        const owner = registry[name]
        if (!owner) return
        if (root.sealed) {
            owner.open = false
            return
        }
        if (registry.polkit && registry.polkit.open) {
            owner.open = false
            return
        }
        const other = Object.keys(registry).some(k => k !== name && k !== "osd" && !!registry[k] && registry[k].open)
        if (Theme.blockSwap && root.busy && other) {
            owner.open = false
            root.pending = name
            return
        }
        root.pending = ""
        close(name)
    }

    function flush() {
        const name = root.pending
        root.pending = ""
        if (!name || !registry[name] || !root.any || root.sealed)
            return
        close(name)
        registry[name].open = true
    }

    IpcHandler {
        target: "modal"
        function dismiss(): void { root.dismiss() }
        function status(): string { return root.any ? root.which : "none" }
    }
}
