import QtQuick
import Quickshell.Io
import "../../config/PollPolicy.js" as PollPolicy
import "Hardware.js" as HW

QtObject {
    id: service

    property bool foreground: false
    readonly property int pollInterval: PollPolicy.interval("gpu", foreground)
    onForegroundChanged: {
        if (foreground) Qt.callLater(function() {
            if (PollPolicy.shouldRefresh(service.foreground, service.readGpu.running))
                service.readGpu.running = true
        })
    }

    property var sample: null
    readonly property bool available: sample !== null
    readonly property string name: available ? sample.name : ""
    readonly property string backend: available ? sample.backend : ""
    readonly property bool usageAvailable: available && sample.usage !== null
    readonly property bool memoryAvailable: available && sample.memoryUsed !== null && sample.memoryTotal !== null
    readonly property bool temperatureAvailable: available && sample.temperature !== null
    readonly property bool powerAvailable: available && sample.power !== null
    readonly property real usage: usageAvailable ? sample.usage : 0
    readonly property real memoryUsed: memoryAvailable ? sample.memoryUsed : 0
    readonly property real memoryTotal: memoryAvailable ? sample.memoryTotal : 0
    readonly property real temperature: temperatureAvailable ? sample.temperature : 0
    readonly property real power: powerAvailable ? sample.power : 0
    readonly property real powerLimit: available && sample.powerLimit !== null ? sample.powerLimit : 0

    property Process readGpu: Process {
        command: ["sh", "-c", HW.gpuProbe]
        stdout: StdioCollector { onStreamFinished: service.sample = HW.parseGpu(text) }
    }

    property Timer gpuPoll: Timer {
        interval: Math.max(1, service.pollInterval)
        repeat: true
        running: service.pollInterval > 0
        onTriggered: if (!service.readGpu.running) service.readGpu.running = true
    }

    Component.onCompleted: readGpu.running = true
}
