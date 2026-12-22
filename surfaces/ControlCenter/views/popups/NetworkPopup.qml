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

        delegate: ImLListRow {
            required property var modelData
            width: ListView.view.width
            height: 36
            radius: 10
            selected: !!modelData.connected
            hovered: netMouse.containsMouse
            normalColor: "transparent"
            hoverColor: Theme.surfaceAlt

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                ImLIcon {
                    name: "wifi"
                    color: modelData.connected ? Theme.coral : Theme.foreground
                    opacity: modelData.connected ? 1 : Math.max(0.45, Math.min(1, Number(modelData.signalStrength) || 0))
                    size: 18
                }
                ImLIcon {
                    name: "lock"
                    visible: !!modelData.security
                    color: Theme.muted
                    size: 16
                }
                Text {
                    Layout.fillWidth: true
                    text: modelData.name
                    color: Theme.foreground
                    font.pixelSize: 13
                    font.bold: modelData.connected
                    elide: Text.ElideRight
                }
                ImLIcon {
                    name: "check"
                    visible: !!modelData.connected
                    color: Theme.coral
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

        ImLIconLabel {
            anchors.centerIn: parent
            iconSize: 18
            iconName: "refresh"
            text: "Rescan networks"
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
