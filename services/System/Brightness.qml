// services/System/Brightness.qml
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property int current: 0
    property int maximum: 100
    readonly property int percent: maximum > 0 ? Math.round(current / maximum * 100) : 0
    property int pendingBrightness: 50
    
    property FileView brightnessFile: FileView {
        path: "/sys/class/backlight/intel_backlight/brightness"
        printErrors: false
        onTextChanged: {
            const val = parseInt(text().trim())
            if (Number.isFinite(val))
            service.current = val
        }
    }
    
    property FileView maxBrightnessFile: FileView {
        path: "/sys/class/backlight/intel_backlight/max_brightness"
        printErrors: false
        onTextChanged: {
            const val = parseInt(text().trim())
            if (Number.isFinite(val) && val > 0)
            service.maximum = val
        }
    }
    
    property Process setBrightnessProcess: Process {
        command: ["brightnessctl", "-d", "intel_backlight", "set", "50%"]
        onExited: {
            service.brightnessFile.reload()
        }
    }
    
    property Timer setBrightnessTimer: Timer {
        interval: 120
        repeat: false
        onTriggered: {
            service.setBrightnessProcess.command = [
                "brightnessctl",
                "-d",
                "intel_backlight",
                "set",
                service.pendingBrightness + "%"
            ]
            if (!service.setBrightnessProcess.running)
            service.setBrightnessProcess.running = true
        }
    }
    
    property Timer brightnessPoll: Timer {
        interval: 250
        repeat: true
        running: true
        onTriggered: {
            service.brightnessFile.reload()
        }
    }
    
    function setBrightness(value) {
        pendingBrightness = Math.max(1, Math.min(100, Math.round(value)))
        setBrightnessTimer.restart()
    }
    
    Component.onCompleted: {
        maxBrightnessFile.reload()
        brightnessFile.reload()
    }
}
