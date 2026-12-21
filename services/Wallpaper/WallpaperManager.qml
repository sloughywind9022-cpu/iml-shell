
import QtQuick
import "../Hyprland/OutputProjection.js" as Output

QtObject {
    id: service
    
    property var outputService: null
    readonly property var connectedOutputs: outputService?.names ?? []
    property var attemptedOutputs: []

    // Dependencies
    property var config: null
    property var library: null
    property var state: null
    property var backendConfig: null
    property var backend: null
    property var apply: null
    
    // Manager state
    property bool initialized: false
    property bool applying: false
    property string error: ""
    
    // Restore state
    property bool restoreStarted: false
    property bool restoring: false
    property var restoreQueue: []
    
    readonly property bool ready:
    initialized
    && config !== null
    && library !== null
    && state !== null
    && backendConfig !== null
    && backend !== null
    && apply !== null
    
    readonly property int wallpaperCount:
    library ? library.count : 0
    
    readonly property string currentWallpaper:
    state ? state.currentWallpaper : ""
    
    // Wait for state and library initialization
    property Connections stateConnections: Connections {
        target: service.state
        
        function onLoadedChanged() {
            service.tryRestore()
        }
    }
    
    property Connections libraryConnections: Connections {
        target: service.library
        
        function onScanningChanged() {
            service.tryRestore()
        }
    }
    
    onConnectedOutputsChanged: {
        attemptedOutputs = Output.retainConnected(attemptedOutputs, connectedOutputs)
        Qt.callLater(() => service.tryRestore())
    }

    // Continue queue after each completed apply
    property Connections applyConnections: Connections {
        target: service.apply
        
        function onApplied(path, monitor) {
            if (service.connectedOutputs.includes(monitor) && !service.attemptedOutputs.includes(monitor))
                service.attemptedOutputs = [...service.attemptedOutputs, monitor]
            if (service.restoring)
                Qt.callLater(() => service.restoreNext())
            else
                Qt.callLater(() => service.tryRestore())
        }

        function onApplyFailed(message) {
            if (service.restoring) {
                console.warn("[WallpaperManager] Restore item failed:", message)
                Qt.callLater(() => service.restoreNext())
            } else {
                Qt.callLater(() => service.tryRestore())
            }
        }
    }
    
    // Initialize service components
    function initialize() {
        if (!config || !library || !state
        || !backendConfig || !backend) {
            error = "Wallpaper service dependencies are missing"
            console.error("[WallpaperManager]", error)
            return false
        }
        
        if (!apply) {
            error = "WallpaperApply is missing"
            return false
        }
        
        apply.library = library
        apply.state = state
        apply.backendConfig = backendConfig
        apply.backend = backend
        
        library.config = config
        state.config = config
        backendConfig.config = config
        backend.config = config
        
        state.load()
        library.scan()
        
        initialized = true
        error = ""
        
        console.info("[WallpaperManager] Initialized")
        
        Qt.callLater(() => {
            tryRestore()
        })
        
        return true
    }
    
    // Restore saved assignments only for connected outputs; keep absent outputs on disk.
    function tryRestore() {
        if (!ready || restoring || apply.applying || !state.loaded || library.scanning
            || !config.persistenceEnabled || connectedOutputs.length === 0)
            return

        const queue = Output.restoreCandidates(state.monitorWallpapers, connectedOutputs,
            attemptedOutputs, path => library.contains(path))
        restoreStarted = true
        if (queue.length === 0) return

        // Attempt once per connection; unplug removes the name from this transient list.
        attemptedOutputs = [...attemptedOutputs, ...queue.map(item => item.monitor)]
        restoreQueue = queue
        restoring = true
        restoreNext()
    }

    function restoreNext() {
        if (!restoring || !apply || apply.applying) return
        while (restoreQueue.length > 0) {
            const next = restoreQueue[0]
            restoreQueue = restoreQueue.slice(1)
            if (!connectedOutputs.includes(next.monitor)) continue
            if (apply.request(next.path, next.monitor, true)) return
            console.warn("[WallpaperManager] Could not queue restore:", next.monitor, apply.error)
        }
        restoring = false
        Qt.callLater(() => service.tryRestore())
    }

    // Apply one wallpaper to a monitor
    function setWallpaper(path, monitorName) {
        if (!ready) {
            error = "Wallpaper service is not ready"
            return false
        }
        
        if (!outputService?.hasOutput(monitorName)) {
            error = "Monitor is not connected: " + monitorName
            return false
        }
        return apply.request(path, monitorName)
    }
    
    // Apply a random wallpaper
    function setRandomWallpaper(monitorName) {
        if (!library || !library.available)
        return false
        
        const path = library.getRandomWallpaper()
        
        if (!path)
        return false
        
        return setWallpaper(path, monitorName)
    }
    
    // Refresh library
    function refreshLibrary() {
        if (!library)
        return
        
        library.scan()
    }
    
    // Start managed backend
    function startBackend() {
        if (!backend)
        return false
        
        if (backend.running || backend.starting)
        return true
        
        return backend.start()
    }
    
    // Stop managed backend
    function stopBackend() {
        if (!backend)
        return false
        
        return backend.stop()
    }
}
