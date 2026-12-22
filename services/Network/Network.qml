
import QtQuick
import Quickshell.Networking
import Quickshell.Io
import "../System/Availability.js" as Cap
import "../../config/PollPolicy.js" as PollPolicy

QtObject {
    id: service

    property bool foreground: false
    onForegroundChanged: {
        if (foreground) Qt.callLater(function() {
            if (service.foreground && service.connected && service.activeInterface !== "") {
                service.rxCounter.reload()
                service.txCounter.reload()
            }
        })
    }
    
    // NetworkManager state
    readonly property bool wifiEnabled:
    Networking.wifiEnabled
    
    readonly property var devices:
    Networking.devices?.values ?? []
    
    // Device discovery
    readonly property var wifiDevices:
    devices.filter(device => device && device.type === DeviceType.Wifi)
    
    readonly property var wiredDevices:
    devices.filter(device => device && device.type === DeviceType.Wired)
    
    readonly property bool available: wifiDevices.length > 0 || wiredDevices.length > 0
    readonly property bool wifiAvailable: wifiDevices.length > 0
    readonly property bool wifiCanToggle: wifiAvailable && Networking.wifiHardwareEnabled
    property bool rxAvailable: false
    property bool txAvailable: false
    readonly property bool speedAvailable: connected && rxAvailable && txAvailable

    // Select devices
    readonly property var wifi:
    Cap.preferredWifi(wifiDevices)
    
    readonly property var wired:
    Cap.preferredWired(wiredDevices)
    
    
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
        const sample = Cap.counterSample(previousRx, previousRxTime, value, Date.now())
        previousRx = sample.previous
        previousRxTime = sample.timestamp
        downloadSpeed = sample.speed
        rxAvailable = sample.available
    }

    function updateTx(value) {
        const sample = Cap.counterSample(previousTx, previousTxTime, value, Date.now())
        previousTx = sample.previous
        previousTxTime = sample.timestamp
        uploadSpeed = sample.speed
        txAvailable = sample.available
    }

    function resetSpeed() {
        updateRx("")
        updateTx("")
    }

    // Read RX counter
    property FileView rxCounter: FileView {
        path: service.activeInterface !== ""
        ? `/sys/class/net/${service.activeInterface}/statistics/rx_bytes`
        : ""
        
        printErrors: false
        preload: true
        
        onLoaded: service.updateRx(text())
        onLoadFailed: service.updateRx("")
    }
    
    // Read TX counter
    property FileView txCounter: FileView {
        path: service.activeInterface !== ""
        ? `/sys/class/net/${service.activeInterface}/statistics/tx_bytes`
        : ""
        
        printErrors: false
        preload: true
        
        onLoaded: service.updateTx(text())
        onLoadFailed: service.updateTx("")
    }
    
    // Sampling interval
    property Timer speedTimer: Timer {
        interval: PollPolicy.interval("network", service.foreground)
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
            rxCounter?.reload()
            txCounter?.reload()
        }
    }
    
    // Active connections
    readonly property var activeWifi: {
        if (!wifi)
        return null
        
        const networks = wifi.networks?.values ?? []
        
        return networks.find(network => network && network.connected) ?? null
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
        
        if (!available)
        return "Unavailable"
        if (wifiAvailable && !wifiCanToggle)
        return "Wi-Fi blocked"
        if (wifiAvailable && !wifiEnabled)
        return "Wi-Fi disabled"
        
        return "Disconnected"
    }
    
    function toggleWifi() {
        if (!wifiCanToggle) return false
        Networking.wifiEnabled = !Networking.wifiEnabled
        return true
    }
    // mini popup
    readonly property var wifiNetworks: {
        if (!wifi) return []
        const list = wifi.networks?.values ?? []
        return Cap.uniqueNetworks(list)
    }
    
    function rescan() {
        if (wifi && wifiCanToggle && wifiEnabled)
        wifi.scannerEnabled = true
    }
    
    function connectNetwork(network) {
        if (wifiCanToggle && wifiEnabled && network && wifiNetworks.includes(network) && !network.connected)
        network.connect()
    }
    
}
