import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    required property string name
    required property bool on
    property string key: root.name
    property string yes: "on"
    property string no: "off"
    property string refusal: ""

    function report() {
        return root.on ? root.yes : root.no
    }

    IpcHandler {
        target: root.name

        function toggle(): string {
            if (root.refusal !== "")
                return root.refusal
            Cfg.set(root.key, !root.on)
            Cfg.flush()
            return root.report()
        }

        function status(): string { return root.report() }
    }
}
