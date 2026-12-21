import QtQuick
import Quickshell.Bluetooth

QtObject {
    id: service
    
    readonly property var adapter:
    Bluetooth.defaultAdapter
    
    readonly property bool available:
    !!adapter
    
    readonly property bool enabled:
    adapter?.enabled ?? false
    
    readonly property var devices:
    adapter?.devices?.values ?? []
    
    readonly property var connectedDevices:
    devices.filter(device => device && device.connected)
    
    readonly property bool connected:
    connectedDevices.length > 0
    
    readonly property string status: {
        if (!available)
        return "Unavailable";
        
        if (!enabled)
        return "Bluetooth Off";
        
        if (connected)
        return connectedDevices[0].name;
        
        return "Bluetooth On";
    }
    
    function toggleBluetooth() {
        if (adapter)
        adapter.enabled = !adapter.enabled;
    }
    // mini popup
    readonly property bool discovering: adapter?.discovering ?? false
    
    function toggleDiscovering() {
        if (adapter && enabled)
        adapter.discovering = !adapter.discovering
    }
    
}