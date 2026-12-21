import QtQuick
import Quickshell.Io
import "Hardware.js" as HW

QtObject {
    id: service
    property var sample: null
    readonly property bool available: sample !== null
    readonly property real cpu: available ? sample.cpu : 0
    readonly property var cores: available ? sample.cores : []

    property Process readTemperature: Process {
        command: ["sh", "-c", HW.temperatureProbe]
        stdout: StdioCollector { onStreamFinished: service.sample = HW.parseTemperature(text) }
    }

    property Timer temperaturePoll: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: if (!service.readTemperature.running) service.readTemperature.running = true
    }

    Component.onCompleted: readTemperature.running = true
}
