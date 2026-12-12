import QtQuick
import QtQuick.Layouts
import "../../../../config"

ColumnLayout {
    Layout.fillWidth: true
    spacing: 10
    id: root
    property var runtime

    RowLayout {
        Layout.fillWidth: true
        ColumnLayout {
            spacing: 2
            Text { text: "Bluetooth"; color: Theme.foreground; font.pixelSize: 16; font.bold: true }
            Text {
                text: root.runtime?.bluetooth.enabled ? "Enabled" : "Disabled"
                color: Theme.muted; font.pixelSize: 12
            }
        }
        Item { Layout.fillWidth: true }

        // Bluetooth Switch
        Rectangle {
            readonly property bool checked: root.runtime?.bluetooth.enabled ?? false
            width: 44; height: 24; radius: 12
            color: checked ? Theme.coral : Theme.borderSubtle
            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                width: 18; height: 18; radius: 9; y: 3
                x: parent.checked ? parent.width - width - 3 : 3
                color: parent.checked ? Theme.textOnAccent : Theme.foregroundMuted
                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.bluetooth.toggleBluetooth()
            }
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

    RowLayout {
        Layout.fillWidth: true
        visible: root.runtime?.bluetooth.enabled ?? false
        Text {
            text: root.runtime?.bluetooth.discovering ? "Discovering..." : "Scan for devices"
            color: Theme.foreground; font.pixelSize: 13
        }
        Item { Layout.fillWidth: true }
        Rectangle {
            width: 28; height: 28; radius: 14
            color: root.runtime?.bluetooth.discovering ? Theme.coral : Theme.surfaceAlt
            Text {
                anchors.centerIn: parent
                text: root.runtime?.bluetooth.discovering ? "✕" : "󰑓"
                color: root.runtime?.bluetooth.discovering ? Theme.textOnAccent : Theme.foreground
                font.pixelSize: 13; font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.bluetooth.toggleDiscovering()
            }
        }
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(260, Math.max(40, contentHeight))
        clip: true
        spacing: 6
        visible: root.runtime?.bluetooth.enabled ?? false
        model: root.runtime?.bluetooth.devices ?? []

        delegate: Rectangle {
            required property var modelData
            width: ListView.view.width
            height: 38
            radius: 10
            color: modelData.connected ? Theme.accentSurface : Theme.surfaceAlt

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 8

                Text {
                    text: modelData.connected ? "󰂱" : "󰂯"
                    color: modelData.connected ? Theme.coral : Theme.foreground
                    font.pixelSize: 15
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.name || modelData.address
                    color: Theme.foreground
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }
                Rectangle {
                    width: 26; height: 26; radius: 13
                    color: Theme.borderSubtle
                    Text {
                        anchors.centerIn: parent
                        text: modelData.connected ? "󰌺" : "󰌹"
                        color: Theme.foreground; font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
                    }
                }
                Rectangle {
                    width: 26; height: 26; radius: 13
                    color: Theme.borderSubtle
                    visible: modelData.paired
                    Text {
                        anchors.centerIn: parent
                        text: "󰩹"
                        color: Theme.coral; font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: modelData.forget()
                    }
                }
            }
        }
    }
}
