
import QtQuick

QtObject {
    id: service
    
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
    
    // Continue queue after each successful apply
    property Connections applyConnections: Connections {
        target: service.apply
        
        function onApplied(path, monitor) {
            if (service.restoring)
            service.restoreNext()
        }
        
        function onApplyFailed(message) {
            if (!service.restoring)
            return
            
            console.error(
            "[WallpaperManager] Restore failed:",
            message
            )
            
            service.restoreQueue = []
            service.restoring = false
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
    
    // Restore saved wallpapers after initialization
    function tryRestore() {
        console.info(
        "[WallpaperManager] Restore check:",
        "ready =", ready,
        "stateLoaded =", state ? state.loaded : "null",
        "libraryScanning =", library ? library.scanning : "null",
        "restoreStarted =", restoreStarted
        )
        
        if (!ready || restoreStarted)
        return
        
        if (!state.loaded || library.scanning)
        return
        
        restoreStarted = true
        
        if (!config.persistenceEnabled) {
            console.info(
            "[WallpaperManager] Persistence disabled; skipping restore"
            )
            return
        }
        
        const assignments = state.monitorWallpapers || ({})
        const monitors = Object.keys(assignments)
        const queue = []
        
        for (const monitorName of monitors) {
            const path = assignments[monitorName]
            
            if (typeof path !== "string" || !path)
            continue
            
            if (!library.contains(path)) {
                console.warn(
                "[WallpaperManager] Skipping missing wallpaper:",
                path,
                "Monitor:",
                monitorName
                )
                continue
            }
            
            queue.push({
                path: path,
                monitor: monitorName
            })
        }
        
        if (queue.length === 0) {
            console.info(
            "[WallpaperManager] No wallpapers to restore"
            )
            return
        }
        
        restoreQueue = queue
        restoring = true
        
        console.info(
        "[WallpaperManager] Restoring",
        queue.length,
        "monitor assignments"
        )
        
        restoreNext()
    }
    
    // Apply the next saved monitor assignment
    function restoreNext() {
        if (!restoring || !apply)
        return
        
        if (restoreQueue.length === 0) {
            restoring = false
            
            console.info(
            "[WallpaperManager] Restore completed"
            )
            return
        }
        
        const next = restoreQueue[0]
        
        restoreQueue = restoreQueue.slice(1)
        
        const accepted = apply.request(
        next.path,
        next.monitor,
        true
        )
        
        if (!accepted) {
            console.warn(
            "[WallpaperManager] Could not queue restore:",
            next.path,
            next.monitor,
            apply.error
            )
            
            restoreNext()
        }
    }
    
    // Apply one wallpaper to a monitor
    function setWallpaper(path, monitorName) {
        if (!ready) {
            error = "Wallpaper service is not ready"
            return false
        }
        
        return apply.request(path, monitorName || "")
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
