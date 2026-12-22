import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../config/IconPolicy.js" as IconPolicy

Rectangle {
    id: root

    property real volume: 0
    property bool muted: false

    implicitWidth: 240
    implicitHeight: 64
    radius: 14
    color: Theme.surface
    border.color: Theme.accent
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        ImLIcon {
            name: IconPolicy.audioIcon(true, root.muted, root.volume * 100)
            color: "#ffffff"
            size: 26
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                text: root.muted ? "Muted" : "Volume · " + Math.round(root.volume * 100) + "%"
                color: "#ffffff"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                radius: 3
                color: '#254a58'

                Rectangle {
                    width: parent.width * (root.muted ? 0 : root.volume)
                    height: parent.height
                    radius: 3
                    color: Theme.accent
                }

            }

        }

    }

}
