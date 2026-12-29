pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland

Singleton {
    id: root

    readonly property bool isHyprland: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property bool isNiri: !isHyprland && !!Quickshell.env("NIRI_SOCKET")
    readonly property bool isSway: !isHyprland && !isNiri && !!Quickshell.env("SWAYSOCK")
    readonly property bool isMango: !isHyprland && !isNiri && !isSway && !!Quickshell.env("MANGO_INSTANCE_SIGNATURE")
    readonly property bool isLucy: !isHyprland && !isNiri && !isSway && !isMango && !!Quickshell.env("LUCY_SOCKET")
    readonly property string backend: isHyprland ? "hyprland" : isNiri ? "niri" : isSway ? "sway" : isMango ? "mango" : isLucy ? "lucy" : ""

    readonly property bool supportsWindowTargets: isHyprland || isSway || isMango || isLucy
    readonly property bool supportsNativeWindowShot: isNiri
    readonly property bool supportsCursorSeed: isHyprland || isMango || isLucy

    readonly property var activeWindowCmd: isHyprland ? ["hyprctl", "-j", "activewindow"]
        : isSway ? ["swaymsg", "-r", "-t", "get_tree"]
        : isMango ? ["mmsg", "get", "focusing-client"]
        : isLucy ? ["lucyctl", "activewindow"]
        : []
    readonly property var cursorPosCmd: isHyprland ? ["hyprctl", "cursorpos"] : isMango ? ["mmsg", "get", "cursorpos"] : isLucy ? ["lucyctl", "cursorpos"] : []
    readonly property var windowListCmd: isHyprland
        ? ["sh", "-c", "hyprctl -j monitors; echo '@@split@@'; hyprctl -j clients"]
        : isSway ? ["swaymsg", "-r", "-t", "get_tree"]
        : isMango ? ["mmsg", "get", "all-clients"]
        : isLucy ? ["lucyctl", "windows"]
        : []
    readonly property var pickWindowCmd: isNiri ? ["niri", "msg", "--json", "pick-window"] : []

    function fullscreenOn(name) {
        if (root.isLucy)
            return Lucy.fullscreenOn(name)
        return !Niri.overview && ToplevelManager.toplevels.values.some(t => t.fullscreen && t.activated
            && t.screens.some(s => s && s.name === name))
    }

    function nativeWindowShotCmd(file, id) {
        if (!root.isNiri)
            return []
        const cmd = ["niri", "msg", "action", "screenshot-window", "--path", file]
        if (id !== undefined && id !== null)
            cmd.push("--id", String(id))
        return cmd
    }

    function focusWorkspaceCmd(id, name) {
        const n = Math.max(1, Math.round(Number(id)))
        if (root.isHyprland)
            return ["sh", "-c", "hyprctl dispatch \"hl.dsp.focus({ workspace = $1 })\" | grep -q '^ok' || hyprctl dispatch workspace \"$1\"", "sh", String(n)]
        if (root.isNiri)
            return ["niri", "msg", "action", "focus-workspace", String(n)]
        if (root.isSway)
            return name ? ["swaymsg", "workspace", name] : ["swaymsg", "workspace", "number", String(n)]
        if (root.isMango)
            return ["mmsg", "dispatch", "view," + n]
        if (root.isLucy)
            return ["lucyctl", "workspace", String(n)]
        return []
    }

    readonly property var logoutCmd: ["sh", "-c",
        "loginctl terminate-session \"$XDG_SESSION_ID\" || " + (
            isHyprland ? "hyprctl dispatch exit"
            : isNiri ? "niri msg action quit --skip-confirmation"
            : isSway ? "swaymsg exit"
            : isMango ? "mmsg dispatch quit"
            : isLucy ? "lucyctl exit"
            : "true")]

    function parseCursorPos(text) {
        if (root.isMango) {
            const p = root.parseJson(text)
            return p && isFinite(p.x) && isFinite(p.y) ? { x: p.x, y: p.y } : null
        }
        const parts = text.trim().split(",")
        if (parts.length !== 2)
            return null
        const x = parseFloat(parts[0])
        const y = parseFloat(parts[1])
        if (!isFinite(x) || !isFinite(y))
            return null
        return { x, y }
    }

    function parseJson(text) {
        try {
            return JSON.parse(text)
        } catch (e) {
            return null
        }
    }

    function swayViews(node, out) {
        if (!node)
            return out
        if (node.window_rect && (node.app_id || node.window_properties || node.pid) && node.type !== "workspace" && node.type !== "output")
            out.push(node)
        for (const c of (node.floating_nodes || []).slice().reverse())
            root.swayViews(c, out)
        for (const c of (node.nodes || []))
            root.swayViews(c, out)
        return out
    }

    function swayBox(v) {
        return { x: v.rect.x + v.window_rect.x, y: v.rect.y + v.window_rect.y, w: v.window_rect.width, h: v.window_rect.height }
    }

    function parseActiveWindow(text) {
        const d = root.parseJson(text)
        if (!d)
            return null
        if (root.isSway) {
            const v = root.swayViews(d, []).find(n => n.focused)
            return v ? root.swayBox(v) : null
        }
        if (root.isMango)
            return d.width > 0 ? { x: d.x, y: d.y, w: d.width, h: d.height } : null
        if (!d.at || !d.size)
            return null
        return { x: d.at[0], y: d.at[1], w: d.size[0], h: d.size[1] }
    }

    function parseWindowList(text) {
        if (root.isSway) {
            const d = root.parseJson(text)
            return d ? root.swayViews(d, []).filter(v => v.visible).map(root.swayBox) : []
        }
        if (root.isMango) {
            const d = root.parseJson(text)
            const rank = c => (c.is_overlay ? 8 : 0) + (c.is_fullscreen ? 4 : 0) + (c.is_floating ? 2 : 0) + (c.is_focused ? 1 : 0)
            return d && d.clients ? d.clients.filter(c => c.is_visible && !c.is_minimized).sort((a, b) => rank(b) - rank(a)).map(c => ({ x: c.x, y: c.y, w: c.width, h: c.height })) : []
        }
        if (root.isLucy) {
            const d = root.parseJson(text)
            const rank = w => (w.workspace === 0 ? 8 : 0) + (w.fullscreen ? 4 : 0) + (w.floating ? 2 : 0) + (w.focused ? 1 : 0)
            return d ? d.filter(w => w.visible).sort((a, b) => rank(b) - rank(a)).map(w => ({ x: w.at[0], y: w.at[1], w: w.size[0], h: w.size[1] })) : []
        }
        const parts = text.split("@@split@@")
        if (parts.length !== 2)
            return []
        const monitors = root.parseJson(parts[0])
        const clients = root.parseJson(parts[1])
        if (!monitors || !clients)
            return []
        const visibleWs = new Set()
        for (const m of monitors) {
            if (m.activeWorkspace)
                visibleWs.add(m.activeWorkspace.id)
            if (m.specialWorkspace && m.specialWorkspace.id !== 0)
                visibleWs.add(m.specialWorkspace.id)
        }
        const rank = c => (c.workspace && c.workspace.id < 0 ? 4 : 0) + (c.fullscreen === 2 ? 2 : 0) + (c.floating ? 1 : 0)
        clients.sort((a, b) => rank(b) - rank(a) || a.focusHistoryID - b.focusHistoryID)
        const list = []
        for (const c of clients) {
            if (!c.mapped || c.hidden)
                continue
            if (!c.workspace || !visibleWs.has(c.workspace.id))
                continue
            list.push({ x: c.at[0], y: c.at[1], w: c.size[0], h: c.size[1] })
        }
        return list
    }

    function parsePickedWindow(text) {
        const d = root.parseJson(text)
        return d && d.id !== undefined ? d.id : null
    }
}
