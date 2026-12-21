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
            Text { text: "Wireless"; color: Theme.foreground; font.pixelSize: 16; font.bold: true }
            Text {
                text: !root.runtime?.network?.wifiAvailable ? "Unavailable" : !root.runtime.network.wifiCanToggle ? "Blocked" : root.runtime.network.wifiEnabled ? "Enabled" : "Disabled"
                color: Theme.muted; font.pixelSize: 12
            }
        }
        Item { Layout.fillWidth: true }

        // Wi-Fi Switch
        PopupToggle {
            enabled: root.runtime?.network?.wifiCanToggle ?? false
            checked: root.runtime?.network.wifiEnabled ?? false
            onToggleRequested: root.runtime?.network.toggleWifi()
        }
    }

    Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

    Text {
        text: (root.runtime?.network.wifiNetworks?.length ?? 0) + " networks available"
        color: Theme.muted; font.pixelSize: 12
        visible: !!root.runtime?.network?.wifiCanToggle && root.runtime.network.wifiEnabled
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(280, Math.max(40, contentHeight))
        clip: true
        spacing: 4
        visible: !!root.runtime?.network?.wifiCanToggle && root.runtime.network.wifiEnabled
        model: root.runtime?.network.wifiNetworks ?? []

        delegate: Rectangle {
            required property var modelData
            width: ListView.view.width
            height: 36
            radius: 10
            color: modelData.connected ? Theme.accentSurface : (netMouse.containsMouse ? Theme.surfaceAlt : "transparent")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: modelData.signalStrength > 0.7 ? "󰤨"
                    : modelData.signalStrength > 0.4 ? "󰤥" : "󰤢"
                    color: modelData.connected ? Theme.coral : Theme.foreground
                    font.pixelSize: 15
                }
                Text {
                    text: modelData.security ? "󰌾" : ""
                    color: Theme.muted
                    font.pixelSize: 12
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.name
                    color: Theme.foreground
                    font.pixelSize: 13
                    font.bold: modelData.connected
                    elide: Text.ElideRight
                }
                Text {
                    text: modelData.connected ? "✓" : ""
                    color: Theme.coral
                    font.bold: true
                }
            }

            MouseArea {
                id: netMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.runtime?.network.connectNetwork(modelData)
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        height: 36
        radius: 10
        color: rescanMouse.containsMouse ? Theme.coralLight : Theme.coral
        visible: !!root.runtime?.network?.wifiCanToggle && root.runtime.network.wifiEnabled

        Text {
            anchors.centerIn: parent
            text: "󰑓  Rescan networks"
            color: Theme.textOnAccent
            font.pixelSize: 13
            font.bold: true
        }

        MouseArea {
            id: rescanMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.runtime?.network.rescan()
        }
    }
}
