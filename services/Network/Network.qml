
import QtQuick
import Quickshell.Networking
import Quickshell.Io

QtObject {
    id: service
    
    // NetworkManager state
    readonly property bool wifiEnabled:
    Networking.wifiEnabled
    
    readonly property var devices:
    Networking.devices?.values ?? []
    
    // Device discovery
    readonly property var wifiDevices:
    devices.filter(device => device.type === DeviceType.Wifi)
    
    readonly property var wiredDevices:
    devices.filter(device => device.type === DeviceType.Wired)
    
    // Select devices
    readonly property var wifi:
    wifiDevices.length > 0 ? wifiDevices[0] : null
    
    readonly property var wired:
    wiredDevices.length > 0 ? wiredDevices[0] : null
    
    
    // Active network interface
    readonly property var activeDevice:
    ethernetConnected ? wired :
    wifiConnected ? wifi : null
    
    readonly property string activeInterface:
    activeDevice?.name ?? ""
    
    // Throughput values (MB/s)
    property real downloadSpeed: 0
    property real uploadSpeed: 0
    
    // Previous RX/TX samples
    property real previousRx: -1
    property real previousTx: -1
    
    property double previousRxTime: 0
    property double previousTxTime: 0
    
    function updateRx(value) {
        const current = Number(value.trim())
        const now = Date.now()
        
        if (!Number.isFinite(current))
        return
        
        if (previousRx >= 0 && current >= previousRx) {
            const elapsed = (now - previousRxTime) / 1000
            
            if (elapsed > 0) {
                downloadSpeed =
                (current - previousRx) / elapsed / 1000000
            }
        } else {
            downloadSpeed = 0
        }
        
        previousRx = current
        previousRxTime = now
    }
    
    function updateTx(value) {
        const current = Number(value.trim())
        const now = Date.now()
        
        if (!Number.isFinite(current))
        return
        
        if (previousTx >= 0 && current >= previousTx) {
            const elapsed = (now - previousTxTime) / 1000
            
            if (elapsed > 0) {
                uploadSpeed =
                (current - previousTx) / elapsed / 1000000
            }
        } else {
            uploadSpeed = 0
        }
        
        previousTx = current
        previousTxTime = now
        
    }
    
    function resetSpeed() {
        previousRx = -1
        previousTx = -1
        
        previousRxTime = 0
        previousTxTime = 0
        
        downloadSpeed = 0
        uploadSpeed = 0
    }
    
    // Read RX counter
    property FileView rxCounter: FileView {
        path: service.activeInterface !== ""
        ? `/sys/class/net/${service.activeInterface}/statistics/rx_bytes`
        : ""
        
        printErrors: false
        
        onTextChanged: {
            service.updateRx(text())
        }
    }
    
    // Read TX counter
    property FileView txCounter: FileView {
        path: service.activeInterface !== ""
        ? `/sys/class/net/${service.activeInterface}/statistics/tx_bytes`
        : ""
        
        printErrors: false
        
        onTextChanged: {
            service.updateTx(text())
        }
    }
    
    // Sampling interval
    property Timer speedTimer: Timer {
        interval: 1000
        repeat: true
        running: service.connected
        
        onTriggered: {
            service.rxCounter.reload()
            service.txCounter.reload()
        }
    }
    
    onActiveInterfaceChanged: {
        resetSpeed()
        
        if (activeInterface !== "") {
            rxCounter.reload()
            txCounter.reload()
        }
    }
    
    // Active connections
    readonly property var activeWifi: {
        if (!wifi)
        return null
        
        const networks = wifi.networks?.values ?? []
        
        return networks.find(network => network.connected) ?? null
    }
    
    readonly property bool wifiConnected:
    activeWifi !== null
    
    readonly property bool ethernetConnected:
    wired?.connected ?? false
    
    readonly property bool connected:
    wifiConnected || ethernetConnected
    
    // Display information
    readonly property string networkName:
    activeWifi?.name ?? ""
    
    readonly property real signalStrength:
    activeWifi?.signalStrength ?? 0
    
    readonly property int signalPercent:
    Math.round(signalStrength * 100)
    
    readonly property string status: {
        if (ethernetConnected)
        return "Ethernet"
        
        if (wifiConnected)
        return "Wi-Fi"
        
        if (!wifiEnabled)
        return "Wi-Fi disabled"
        
        return "Disconnected"
    }
    
    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
    // mini popup
    readonly property var wifiNetworks: {
        if (!wifi) return []
        const list = wifi.networks?.values ?? []
        // Lọc trùng SSID và sắp xếp theo độ mạnh sóng
        const map = {}
        for (const net of list) {
            if (!net.name) continue
            if (!map[net.name] || net.signalStrength > map[net.name].signalStrength)
            map[net.name] = net
        }
        return Object.values(map).sort((a, b) => b.signalStrength - a.signalStrength)
    }
    
    function rescan() {
        if (wifi)
        wifi.scannerEnabled = true
    }
    
    function connectNetwork(network) {
        if (network && !network.connected)
        network.connect()
    }
    
}
