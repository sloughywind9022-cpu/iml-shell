// surfaces/ControlCenter/views/QuickPopup.qml
import QtQuick
import QtQuick.Layouts
import "../../../config"

Rectangle {
    id: root
    
    property var runtime
    property string activeCategory: "" // "network" | "bluetooth" | "audio" | "battery" | ""
    readonly property bool hovered: subHover.hovered
    
    visible: activeCategory !== ""
    width: 320
    height: Math.min(540, Math.max(180, contentCol.implicitHeight + 36))
    radius: 14
    color: Theme.surface
    border.width: 1
    border.color: Theme.borderSubtle
    
    HoverHandler {
        id: subHover
    }
    
    ColumnLayout {
        id: contentCol
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
            margins: 18
        }
        spacing: 12
        
        // ================= 1. NETWORK =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.activeCategory === "network"
            
            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    spacing: 2
                    Text { text: "Wireless"; color: Theme.foreground; font.pixelSize: 16; font.bold: true }
                    Text {
                        text: root.runtime?.network.wifiEnabled ? "Enabled" : "Disabled"
                        color: Theme.muted; font.pixelSize: 12
                    }
                }
                Item { Layout.fillWidth: true }
                
                // Wi-Fi Switch
                Rectangle {
                    readonly property bool checked: root.runtime?.network.wifiEnabled ?? false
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
                        onClicked: root.runtime?.network.toggleWifi()
                    }
                }
            }
            
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }
            
            Text {
                text: (root.runtime?.network.wifiNetworks?.length ?? 0) + " networks available"
                color: Theme.muted; font.pixelSize: 12
                visible: root.runtime?.network.wifiEnabled ?? false
            }
            
            ListView {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(280, Math.max(40, contentHeight))
                clip: true
                spacing: 4
                visible: root.runtime?.network.wifiEnabled ?? false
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
                visible: root.runtime?.network.wifiEnabled ?? false
                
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
        
        // ================= 2. BLUETOOTH =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.activeCategory === "bluetooth"
            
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
        
        // ================= 3. AUDIO =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10
            visible: root.activeCategory === "audio"
            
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
        
        // ================= 4. BATTERY & KEEP AWAKE =================
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 12
            visible: root.activeCategory === "battery"
            
            RowLayout {
                Layout.fillWidth: true
                spacing: 12
                
                // Vòng tròn icon tách cà phê
                Rectangle {
                    width: 42
                    height: 42
                    radius: 21
                    color: (root.runtime?.inhibit?.active ?? false) ? Theme.coral : Theme.surfaceAlt
                    
                    Text {
                        anchors.centerIn: parent
                        text: (root.runtime?.inhibit?.active ?? false) ? "󰅶" : "󰾪"
                        color: (root.runtime?.inhibit?.active ?? false) ? Theme.textOnAccent : Theme.foregroundMuted
                        font.pixelSize: 20
                    }
                }
                
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    
                    Text {
                        text: root.runtime?.inhibit?.titleText ?? "Keep awake"
                        color: Theme.foreground
                        font.pixelSize: 15
                        font.bold: true
                    }
                    
                    Text {
                        text: root.runtime?.inhibit?.subtitleText ?? "Allowing sleep mode"
                        color: Theme.muted
                        font.pixelSize: 12
                    }
                }
                
                // Công tắc gạt đồng bộ
                Rectangle {
                    readonly property bool checked: root.runtime?.inhibit?.active ?? false
                    width: 46
                    height: 26
                    radius: 13
                    color: checked ? Theme.coral : Theme.borderSubtle
                    
                    Behavior on color { ColorAnimation { duration: 150 } }
                    
                    Rectangle {
                        width: 20
                        height: 20
                        radius: 10
                        y: 3
                        x: parent.checked ? parent.width - width - 3 : 3
                        color: parent.checked ? Theme.textOnAccent : Theme.foregroundMuted
                        
                        Text {
                            anchors.centerIn: parent
                            text: parent.parent.checked ? "✓" : ""
                            color: Theme.coral
                            font.pixelSize: 11
                            font.bold: true
                        }
                        
                        Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                    }
                    
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.runtime?.inhibit?.toggle()
                    }
                }
            }
            
            // Pill badge "Active since HH:mm" khi đang bật
            Rectangle {
                visible: (root.runtime?.inhibit?.active ?? false) && (root.runtime?.inhibit?.badgeText ?? "") !== ""
                height: 28
                implicitWidth: sinceText.implicitWidth + 24
                radius: 14
                color: Theme.surfaceAlt
                border.width: 1
                border.color: Theme.borderSubtle
                
                Text {
                    id: sinceText
                    anchors.centerIn: parent
                    text: root.runtime?.inhibit?.badgeText ?? ""
                    color: Theme.foregroundMuted
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
        
    }
}
