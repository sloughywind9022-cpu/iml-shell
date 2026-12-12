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
        delegate: Rectangle {
            required property var modelData
            readonly property bool isDefault: modelData.id === root.runtime?.audio.sink?.id
            Layout.fillWidth: true
            height: 34
            radius: 8
            color: isDefault ? Theme.accentSurface : Theme.surfaceAlt

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10; anchors.rightMargin: 10
                spacing: 8
                Text {
                    text: isDefault ? "◉" : "○"
                    color: isDefault ? Theme.coral : Theme.muted
                    font.pixelSize: 14
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.description || modelData.name
                    color: Theme.foreground; font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.audio.setDefaultSink(modelData)
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

    Text { text: "Input device"; color: Theme.foreground; font.pixelSize: 15; font.bold: true }

    Repeater {
        model: root.runtime?.audio.sources ?? []
        delegate: Rectangle {
            required property var modelData
            readonly property bool isDefault: modelData.id === root.runtime?.audio.source?.id
            Layout.fillWidth: true
            height: 34
            radius: 8
            color: isDefault ? Theme.accentSurface : Theme.surfaceAlt

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10; anchors.rightMargin: 10
                spacing: 8
                Text {
                    text: isDefault ? "◉" : "○"
                    color: isDefault ? Theme.coral : Theme.muted
                    font.pixelSize: 14
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.description || modelData.name
                    color: Theme.foreground; font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.audio.setDefaultSource(modelData)
            }
        }
    }
}
