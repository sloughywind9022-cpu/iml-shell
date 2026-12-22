import QtQuick
import QtQuick.Layouts
import "../../config"

Rectangle {
    id: root

    property real brightness: 0

    implicitWidth: 240
    implicitHeight: 64
    radius: 14
    color: Theme.surface
    border.color: "#ffffff18"
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 12

        ImLIcon {
            name: "brightness"
            color: "#ffffff"
            size: 26
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            Text {
                text: "Brightness · " + Math.round(root.brightness * 100) + "%"
                color: "#ffffff"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 5
                radius: 3
                color: "#ffffff22"

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, root.brightness))
                    height: parent.height
                    radius: 3
                    color: Theme.accent
                }

            }

        }

    }

}
