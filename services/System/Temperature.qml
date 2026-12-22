import QtQuick
import Quickshell.Io
import "../../config/PollPolicy.js" as PollPolicy
import "Hardware.js" as HW

QtObject {
    id: service

    property bool foreground: false
    readonly property int pollInterval: PollPolicy.interval("temperature", foreground)
    onForegroundChanged: {
        if (foreground) Qt.callLater(function() {
            if (PollPolicy.shouldRefresh(service.foreground, service.readTemperature.running))
                service.readTemperature.running = true
        })
    }
    property var sample: null
    readonly property bool available: sample !== null
    readonly property real cpu: available ? sample.cpu : 0
    readonly property var cores: available ? sample.cores : []

    property Process readTemperature: Process {
        command: ["sh", "-c", HW.temperatureProbe]
        stdout: StdioCollector { onStreamFinished: service.sample = HW.parseTemperature(text) }
    }

    property Timer temperaturePoll: Timer {
        interval: Math.max(1, service.pollInterval)
        repeat: true
        running: service.pollInterval > 0
        onTriggered: if (!service.readTemperature.running) service.readTemperature.running = true
    }

    Component.onCompleted: readTemperature.running = true
}
