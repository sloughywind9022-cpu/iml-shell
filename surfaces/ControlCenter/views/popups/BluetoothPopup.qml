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
                text: !root.runtime?.bluetooth?.available ? "Unavailable" : root.runtime.bluetooth.enabled ? "Enabled" : "Disabled"
                color: Theme.muted; font.pixelSize: 12
            }
        }
        Item { Layout.fillWidth: true }

        // Bluetooth Switch
        PopupToggle {
            enabled: root.runtime?.bluetooth?.available ?? false
            checked: root.runtime?.bluetooth.enabled ?? false
            onToggleRequested: root.runtime?.bluetooth.toggleBluetooth()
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
            ImLIcon {
                anchors.centerIn: parent
                name: root.runtime?.bluetooth.discovering ? "close" : "refresh"
                color: root.runtime?.bluetooth.discovering ? Theme.textOnAccent : Theme.foreground
                size: 18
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

                ImLIcon {
                    name: modelData.connected ? "bluetooth-connected" : "bluetooth"
                    color: modelData.connected ? Theme.coral : Theme.foreground
                    size: 20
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
                    ImLIcon {
                        anchors.centerIn: parent
                        name: modelData.connected ? "close" : "bluetooth-connected"
                        color: Theme.foreground; size: 18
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
                    ImLIcon {
                        anchors.centerIn: parent
                        name: "clear"
                        color: Theme.coral; size: 18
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
