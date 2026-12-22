import QtQuick
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

ImLTile {
    id: root
    property var runtime
    selected: !!(root.runtime?.network?.wifiCanToggle && root.runtime.network.wifiEnabled)
    primaryEnabled: root.runtime?.network?.wifiCanToggle ?? false
    iconName: IconPolicy.networkIcon(root.runtime?.network?.ethernetConnected ?? false, root.runtime?.network?.wifiEnabled ?? false, root.runtime?.network?.connected ?? false)
    labelLines: 1
    label: {
        if (!root.runtime)
        return "Wi-Fi"
        
        const network = root.runtime.network
        
        if (!network?.wifiAvailable)
        return network?.ethernetConnected ? "Ethernet" : "Wi-Fi unavailable"
        if (!network.wifiCanToggle)
        return "Wi-Fi blocked"
        if (!network.wifiEnabled)
        return "Wi-Fi Off"
        
        if (network.wifiConnected)
        return network.networkName
        
        return "Wi-Fi"
    }
    onPrimaryClicked: root.runtime.network.toggleWifi()
}
