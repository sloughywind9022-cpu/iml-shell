import QtQuick
import "../../../config"
import "../../../config/IconPolicy.js" as IconPolicy

ImLTile {
    id: root
    property var runtime
    selected: !!(root.runtime?.bluetooth?.enabled ?? false)
    primaryEnabled: root.runtime?.bluetooth?.available ?? false
    iconName: IconPolicy.bluetoothIcon(root.runtime?.bluetooth?.available ?? false, root.runtime?.bluetooth?.enabled ?? false, root.runtime?.bluetooth?.connected ?? false)
    labelLines: 1
    label: {
        if (!root.runtime)
        return "Bluetooth"
        
        const bluetooth = root.runtime.bluetooth
        
        if (!bluetooth?.available)
        return "Bluetooth Unavailable"
        
        if (!bluetooth.enabled)
        return "Bluetooth Off"
        
        if (bluetooth.connected)
        return bluetooth.connectedDevices?.[0]?.name ?? "Bluetooth"
        
        return "Bluetooth"
    }
    onPrimaryClicked: root.runtime.bluetooth.toggleBluetooth()
}
