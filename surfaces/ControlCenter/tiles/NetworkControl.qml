
import QtQuick
import QtQuick.Controls
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

Rectangle {
    id: root
    
    property var runtime
    signal rightClicked()
    
    width:  (parent.width - 10) / 2
    height: 76
    radius: 15
    
    color: root.runtime?.network?.wifiCanToggle && root.runtime.network.wifiEnabled
    ? Theme.accentSurface
    : Theme.surfaceAlt
    
    Behavior on color {
        ColorAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }
    
    border.width: 1
    border.color: tileMouse.pressed ? Theme.accentLight
    : tileHover.hovered ? Theme.accent
    : Theme.borderSubtle
    
    Behavior on border.color {
        ColorAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }
    
    ImLIcon {
        id: tileIcon
        anchors.left: parent.left
        anchors.leftMargin: Theme.spaceMd
        anchors.verticalCenter: parent.verticalCenter
        name: IconPolicy.networkIcon(root.runtime?.network?.ethernetConnected ?? false, root.runtime?.network?.wifiEnabled ?? false, root.runtime?.network?.connected ?? false)
        size: Theme.iconMedium
        color: Theme.foreground
    }
    Text {
        anchors.left: tileIcon.right
        anchors.leftMargin: Theme.spaceSm
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 12
        
        text: {
            if (!root.runtime)
            return "Wi-Fi"
            
            const network = root.runtime.network
            
            if (!network.wifiAvailable)
            return network.ethernetConnected ? "Ethernet" : "Wi-Fi unavailable"
            if (!network.wifiCanToggle)
            return "Wi-Fi blocked"
            if (!network.wifiEnabled)
            return "Wi-Fi Off"
            
            if (network.wifiConnected)
            return network.networkName
            
            return "Wi-Fi"
        }
        
        color: Theme.foreground
        font.pixelSize: 14
        font.bold: true
        elide: Text.ElideRight
        maximumLineCount: 1
    }
    
    HoverHandler {
        id: tileHover
    }
    
    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: "#ffffff"
        
        opacity: tileMouse.pressed ? 0.12
        : tileHover.hovered ? 0.06
        : 0
        
        Behavior on opacity {
            NumberAnimation {
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }
    
    
    
    MouseArea {
        id: tileMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) {
                root.rightClicked()
            } else if (root.runtime?.network?.wifiCanToggle) {
                root.runtime.network.toggleWifi()
            }
        }
    }
    
    scale: tileMouse.pressed ? 0.97
    : tileHover.hovered ? 1.025
    : 1.0
    
    Behavior on scale {
        NumberAnimation {
            duration: 120
            easing.type: Easing.OutCubic
        }
    }
}
