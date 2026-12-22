
import QtQuick
import Quickshell
import Quickshell.Io
import "../../config/PollPolicy.js" as PollPolicy

QtObject {
    id: service

    property bool foreground: false
    readonly property int pollInterval: PollPolicy.interval("uptime", foreground)
    onForegroundChanged: {
        if (foreground) Qt.callLater(function() {
            if (PollPolicy.shouldRefresh(service.foreground, service.reader.running))
                service.reader.running = true
        })
    }
    
    property real seconds: 0
    property bool available: false
    
    readonly property int totalSeconds: Math.floor(seconds)
    readonly property int days: Math.floor(totalSeconds / 86400)
    readonly property int hours: Math.floor((totalSeconds % 86400) / 3600)
    readonly property int minutes: Math.floor((totalSeconds % 3600) / 60)
    
    readonly property string formatted: {
        if (!available) return "N/A"
        if (days > 0)
        return days + "d " + hours + "h " + minutes + "m"
        
        if (hours > 0)
        return hours + "h " + minutes + "m"
        
        return minutes + "m " + (totalSeconds % 60) + "s"
    }
    
    property Process reader: Process {
        command: ["cat", "/proc/uptime"]
        
        onExited: function(exitCode) { if (exitCode !== 0) service.available = false }
        stdout: StdioCollector {
            onStreamFinished: {
                const sample = text.trim().split(/\s+/)[0]
                const value = sample ? Number(sample) : NaN
                
                service.available = Number.isFinite(value) && value >= 0
                if (service.available) service.seconds = value
            }
        }
    }
    
    property Timer refreshTimer: Timer {
        interval: Math.max(1, service.pollInterval)
        repeat: true
        running: service.pollInterval > 0
        
        onTriggered: {
            if (!service.reader.running)
            service.reader.running = true
        }
    }
    
    Component.onCompleted: {
        reader.running = true
    }
}
