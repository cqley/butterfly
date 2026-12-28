import qs.features.notifications
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    function label(e) {
        const named = e.ID_MODEL_ENC && e.ID_MODEL !== e.ID_MODEL_ID
            ? e.ID_MODEL_ENC.replace(/\\x([0-9a-f]{2})/gi, (m, hex) => String.fromCharCode(parseInt(hex, 16))).trim()
            : ""
        return named || e.ID_MODEL_FROM_DATABASE || e.ID_VENDOR_FROM_DATABASE || "unknown device"
    }

    function read(block) {
        const e = {}
        for (const line of block.split("\n")) {
            const cut = line.indexOf("=")
            if (cut > 0)
                e[line.slice(0, cut)] = line.slice(cut + 1)
        }
        if (e.DEVTYPE !== "usb_device" || String(e.TYPE).startsWith("9/"))
            return
        if (e.ACTION === "add")
            Notifs.pushSystem("usb connected", root.label(e), true, "usb")
        else if (e.ACTION === "remove")
            Notifs.pushSystem("usb disconnected", root.label(e), false, "usb")
    }

    Process {
        running: true
        command: ["setpriv", "--pdeathsig", "TERM", "udevadm", "monitor", "--udev", "--property", "--subsystem-match=usb/usb_device"]
        stdout: SplitParser {
            splitMarker: "\n\n"
            onRead: block => root.read(block)
        }
    }
}
