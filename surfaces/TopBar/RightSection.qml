import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../config"
import "../../config/IconPolicy.js" as IconPolicy

Item {
    id: root
    
    property var network
    property var audio
    property var battery
    property var notifications: null
    signal bellClicked()
    
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    
    RowLayout {
        id: content
        
        anchors.fill: parent
        spacing: 12
        
        // Network
        RowLayout {
            spacing: 5
            
            ImLIcon {
                name: IconPolicy.networkIcon(network?.ethernetConnected ?? false, network?.wifiEnabled ?? false, network?.connected ?? false)
                color: Theme.coral
                size: 20
            }
            
            Text {
                text: network?.connected ? (network.ethernetConnected ? "Ethernet" : network.networkName) : (network?.status ?? "Disconnected")
                color: Theme.foreground
                font.pixelSize: 11
            }
            
        }
        
        // Audio
        RowLayout {
            spacing: 5
            visible: audio?.available ?? false
            
            ImLIcon {
                name: IconPolicy.audioIcon(audio?.available ?? false, audio?.muted ?? false, audio?.volumePercent ?? 0)
                color: Theme.coral
                size: 20
            }
            
        }
        
        // Battery
        RowLayout {
            spacing: 5
            visible: battery?.available ?? false
            
            ImLIcon {
                name: IconPolicy.batteryIcon(battery?.available ?? false, battery?.percentageInt ?? 0, battery?.status ?? "")
                color: (battery?.percentageInt ?? 100) <= 20 && battery?.onBattery ? Theme.danger : Theme.coral
                size: 20
            }
            
            Text {
                text: (battery?.percentageInt ?? 0) + "%"
                color: Theme.foreground
                font.pixelSize: 11
            }
            
        }
        
    }
    
}
