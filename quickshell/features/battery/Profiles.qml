pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    property bool reachable: false
    property int testProfile: PowerProfile.Balanced
    readonly property bool real: Battery.available && !Battery.testMode
    readonly property bool ready: Battery.testMode || root.real && root.reachable
    readonly property int profile: Battery.testMode ? root.testProfile
        : root.ready ? PowerProfiles.profile
        : PowerProfile.Balanced
    readonly property bool saver: root.profile === PowerProfile.PowerSaver
    readonly property bool fast: root.profile === PowerProfile.Performance
    readonly property string label: root.saver ? "saver" : root.fast ? "performance" : "balanced"

    function next() {
        if (!root.ready)
            return
        const canFast = Battery.testMode || PowerProfiles.hasPerformanceProfile
        const to = root.saver ? PowerProfile.Balanced
            : !root.fast && canFast ? PowerProfile.Performance
            : PowerProfile.PowerSaver
        if (Battery.testMode)
            root.testProfile = to
        else
            PowerProfiles.profile = to
    }

    function look() {
        if (root.real)
            check.running = true
    }

    onRealChanged: root.look()
    Component.onCompleted: root.look()

    Process {
        id: check
        command: ["sh", "-c",
            "n=org.freedesktop.UPower.PowerProfiles; p=/org/freedesktop/UPower/PowerProfiles; "
            + "busctl --system get-property $n $p $n ActiveProfile >/dev/null 2>&1 || "
            + "dbus-send --system --print-reply --dest=$n $p org.freedesktop.DBus.Properties.Get string:$n string:ActiveProfile >/dev/null 2>&1"]
        onExited: code => root.reachable = code === 0
    }
}
