import QtQuick
import Quickshell.Io
import "Hardware.js" as HW

QtObject {
    id: service

    property int current: 0
    property int maximum: 0
    property string device: ""
    property bool available: false
    property bool canSet: false
    property string lastError: ""
    readonly property int percent: maximum > 0 ? Math.round(current / maximum * 100) : 0
    property int pendingBrightness: -1
    property string pendingDevice: ""
    signal levelChanged()

    function applyProbe(data) {
        const next = HW.parseBacklight(data, device)
        const before = percent
        const same = available && next !== null && device === next.name
        if (!same) {
            pendingBrightness = -1
            pendingDevice = ""
            lastError = ""
        }
        device = next ? next.name : ""
        current = next ? next.current : 0
        maximum = next ? next.maximum : 0
        available = next !== null
        canSet = available && next.canSet
        if (same && before !== percent)
            levelChanged()
    }

    property Process probe: Process {
        command: ["sh", "-c", HW.backlightProbe]
        stdout: StdioCollector { onStreamFinished: service.applyProbe(text) }
    }

    function refresh() {
        if (!probe.running) probe.running = true
    }

    property Process setter: Process {
        onExited: function(exitCode) {
            service.lastError = exitCode === 0 ? "" : "Brightness write failed"
            service.refresh()
            if (service.pendingBrightness >= 0) service.debounce.restart()
        }
    }

    property Timer debounce: Timer {
        interval: 120
        onTriggered: {
            if (service.setter.running) return
            if (!service.canSet || service.pendingDevice !== service.device || service.pendingBrightness < 0) {
                service.pendingBrightness = -1
                return
            }
            service.setter.command = ["brightnessctl", "-d", service.device, "set", service.pendingBrightness + "%"]
            service.pendingBrightness = -1
            service.setter.running = true
        }
    }

    property Timer poll: Timer {
        interval: 500
        repeat: true
        running: true
        onTriggered: service.refresh()
    }

    function setBrightness(value) {
        if (!canSet || !Number.isFinite(value)) return
        pendingBrightness = Math.max(1, Math.min(100, Math.round(value)))
        pendingDevice = device
        debounce.restart()
    }

    Component.onCompleted: refresh()
}
