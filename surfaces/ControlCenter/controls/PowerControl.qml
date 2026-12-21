
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../../config"

Item {
    id: root
    
    property var runtime
    
    implicitWidth: parent ? parent.width : 0
    implicitHeight: powerContent.implicitHeight
    
    Column {
        id: powerContent
        
        width: parent.width
        spacing: 8
        
        Text {
            text: root.runtime?.power?.available ? "Power Mode" : "Power Mode · N/A"
            color: Theme.foreground
            font.pixelSize: 13
            font.bold: true
        }
        
        Row {
            width: parent.width
            spacing: 8
            
            Repeater {
                model: [
                    { label: "Saver", value: "power-saver" },
                    { label: "Balanced", value: "balanced" },
                    { label: "Performance", value: "performance" }
                ]
                
                Rectangle {
                    required property var modelData
                    
                    width: (parent.width - 16) / 3
                    height: 48
                    opacity: mouseArea.enabled ? 1 : 0.45
                    radius: 12
                    
                    color: root.runtime?.power.profile === modelData.value
                    ? (modelData.value === "power-saver" ? Theme.successSurface
                    : modelData.value === "performance" ? Theme.warningSurface
                    : Theme.accentSurface)
                    : Theme.surfaceAlt
                    
                    border.width: 1
                    border.color: root.runtime?.power.profile === modelData.value
                    ? (modelData.value === "power-saver" ? Theme.success
                    : modelData.value === "performance" ? Theme.warning
                    : Theme.accent)
                    : Theme.borderSubtle
                    
                    scale: mouseArea.pressed ? 0.96 : 1.0
                    
                    Behavior on scale {
                        NumberAnimation {
                            duration: 120
                            easing.type: Easing.OutCubic
                        }
                    }
                    
                    Behavior on color {
                        ColorAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }
                    
                    Behavior on border.color {
                        ColorAnimation {
                            duration: 220
                            easing.type: Easing.OutCubic
                        }
                    }
                    
                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: Theme.foreground
                        font.pixelSize: 11
                        font.bold: true
                    }
                    
                    MouseArea {
                        id: mouseArea
                        
                        anchors.fill: parent
                        enabled: root.runtime?.power?.available && root.runtime.power.profiles.includes(modelData.value)
                        cursorShape: Qt.PointingHandCursor
                        
                        onClicked: {
                            if (root.runtime?.power)
                            root.runtime.power.setProfile(modelData.value)
                        }
                    }
                }
            }
        }
    }
}
