// surfaces/ControlCenter/QuickSettings.qml
import QtQuick
import "../../config"

Column {
    id: root
    property var runtime
    signal subPopupRequested(string category)
    spacing: 14

    Text {
        text: "Quick Settings"
        color: Theme.foreground
        font.pixelSize: 14
        font.bold: true
    }

    Grid {
        width: parent.width
        columns: 2
        spacing: 10
    
        NetworkControl {
            runtime: root.runtime
            onRightClicked: root.subPopupRequested("network")
        }
    
        BluetoothControl {
            runtime: root.runtime
            onRightClicked: root.subPopupRequested("bluetooth")
        }
    
        Repeater {
            model: ["Audio", "Battery"]
        
            Rectangle {
                required property string modelData
                readonly property bool inhibitActive: modelData === "Battery" && (root.runtime?.inhibit?.active ?? false)
            
                width: (parent.width - 10) / 2
                height: 76
                radius: 15
                color: {
                    if (modelData === "Audio" && root.runtime?.audio.available && !root.runtime.audio.muted)
                    return Theme.accentSurface;
                    if (modelData === "Battery")
                    return inhibitActive ? Theme.coralSubtle : (root.runtime?.battery.available ? Theme.accentSurface : Theme.surfaceAlt);
                    return Theme.surfaceAlt;
                }
            
                Behavior on color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            
                border.width: 1
                border.color: tileMouse.pressed ? Theme.accentLight
                : inhibitActive ? Theme.coral
                : tileHover.hovered ? Theme.accent
                : Theme.borderSubtle
            
                Behavior on border.color { ColorAnimation { duration: 180; easing.type: Easing.OutCubic } }
            
                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    width: parent.width - anchors.leftMargin - anchors.rightMargin
                    text: {
                        if (modelData === "Audio") {
                            const audio = root.runtime?.audio;
                            if (!audio || !audio.available) return "No Audio";
                            if (audio.muted) return "Audio Muted";
                            return audio.deviceName;
                        }
                        if (modelData === "Battery") {
                            const batText = root.runtime?.battery.displayText ?? "Battery";
                            return inhibitActive ? (batText + "\nKeep awake · " + root.runtime.inhibit.startedAt) : batText;
                        }
                        return modelData;
                    }
                    color: inhibitActive ? Theme.coral : Theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                    elide: Text.ElideRight
                    maximumLineCount: 2
                }
            
                HoverHandler { id: tileHover }
            
                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: "#ffffff"
                    opacity: tileMouse.pressed ? 0.12 : tileHover.hovered ? 0.06 : 0
                }
            
                MouseArea {
                    id: tileMouse
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            root.subPopupRequested(modelData.toLowerCase())
                        } else if (modelData === "Audio" && root.runtime) {
                            root.runtime.audio.toggleMute()
                        } else if (modelData === "Battery" && root.runtime?.inhibit) {
                            root.runtime.inhibit.toggle(0)
                        }
                    }
                }
            
                scale: tileMouse.pressed ? 0.97 : tileHover.hovered ? 1.025 : 1.0
                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
        }
    }
}
