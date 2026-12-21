import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../config"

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
            
            Text {
                text: network.ethernetConnected ? "󰈀" : "󰖩"
                color: Theme.coral
                font.pixelSize: 16
            }
            
            Text {
                text: network.connected ? network.ethernetConnected ? "Ethernet" : network.networkName : network.status
                color: Theme.foreground
                font.pixelSize: 11
            }
            
        }
        
        // Audio
        RowLayout {
            spacing: 5
            visible: audio.available
            
            Text {
                text: {
                    if (audio.muted)
                    return "󰝟";
                    
                    if (audio.volumePercent === 0)
                    return "󰖁";
                    
                    if (audio.volumePercent < 50)
                    return "󰖀";
                    
                    return "󰕾";
                }
                color: Theme.coral
                font.pixelSize: 16
            }
            
        }
        
        // Battery
        RowLayout {
            spacing: 5
            visible: battery.available
            
            Text {
                text: {
                    if (!battery.onBattery)
                    return "󰂄";
                    
                    if (battery.percentageInt <= 10)
                    return "󰁺";
                    
                    if (battery.percentageInt <= 25)
                    return "󰁻";
                    
                    if (battery.percentageInt <= 50)
                    return "󰁼";
                    
                    if (battery.percentageInt <= 75)
                    return "󰁽";
                    
                    return "󰁹";
                }
                color: battery.percentageInt <= 20 && battery.onBattery ? Theme.danger : Theme.coral
                font.pixelSize: 16
            }
            
            Text {
                text: battery.percentageInt + "%"
                color: Theme.foreground
                font.pixelSize: 11
            }
            
        }
        
    }
    
}
