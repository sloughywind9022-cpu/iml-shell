import QtQuick
import QtQuick.Layouts
import "../../../../config"

ColumnLayout {
    Layout.fillWidth: true
    spacing: 10
    id: root
    property var runtime

    Text { text: "Output device"; color: Theme.foreground; font.pixelSize: 15; font.bold: true }

    Repeater {
        model: root.runtime?.audio.sinks ?? []
        delegate: AudioDeviceRow {
            required property var modelData
            selected: modelData.id === root.runtime?.audio.sink?.id
            deviceLabel: modelData.description || modelData.name
            onActivated: root.runtime?.audio.setDefaultSink(modelData)
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

    Text { text: "Input device"; color: Theme.foreground; font.pixelSize: 15; font.bold: true }

    Repeater {
        model: root.runtime?.audio.sources ?? []
        delegate: AudioDeviceRow {
            required property var modelData
            selected: modelData.id === root.runtime?.audio.source?.id
            deviceLabel: modelData.description || modelData.name
            onActivated: root.runtime?.audio.setDefaultSource(modelData)
        }
    }
}
