
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    // Configuration dependency
    property var config: null
    
    // Persistent state
    property string currentWallpaper: ""
    property var monitorWallpapers: ({})
    property var history: []
    
    property bool loaded: false
    property bool dirty: false
    property bool saving: false
    property string error: ""
    
    readonly property int historyLimit: 20
    
    // Ensure state directory exists before accessing the file
    property Process directoryProcess: Process {
        command: service.config
        ? ["mkdir", "-p", service.config.stateDirectory]
        : []
        
        onExited: (exitCode, exitStatus) => {
            console.info(
            "[WallpaperState] Directory process exited:",
            exitCode
            )
            
            if (exitCode !== 0) {
                service.error = "Cannot create wallpaper state directory"
                service.loaded = true
                console.error("[WallpaperState]", service.error)
                return
            }
            
            console.info(
            "[WallpaperState] FileView before reload:",
            "path =", service.stateFile.path,
            "loaded =", service.stateFile.loaded
            )
            
            Qt.callLater(() => {
                console.info("[WallpaperState] Starting FileView reload")
                
                service.stateFile.reload()
            })
        }
        
    }
    
    // Read and write persistent state
    property FileView stateFile: FileView {
        path: service.config
        ? service.config.persistenceFile
        : ""
        
        preload: true
        
        onLoaded: {
            console.info("[WallpaperState] File loaded")
            service.loadFromText(text())
        }
        
        onLoadFailed: error => {
            console.error(
            "[WallpaperState] File load failed:",
            error
            )
            
            // Error code 2: file does not exist (first launch)
            if (error === 2) {
                service.initializeEmptyState()
                return
            }
            
            service.error = "Failed to load wallpaper state: " + error
            service.loaded = true
            console.error("[WallpaperState]", service.error)
        }
        
        onSaved: {
            service.saving = false
            service.dirty = false
            service.error = ""
            console.info("[WallpaperState] State saved")
        }
        
        onSaveFailed: error => {
            service.saving = false
            service.dirty = true
            service.error = "Failed to save wallpaper state: " + error
            console.error("[WallpaperState]", service.error)
        }
    }
    
    // Debounced save
    property Timer saveTimer: Timer {
        interval: 500
        repeat: false
        
        onTriggered: {
            service.save()
        }
    }
    
    function load() {
        console.info("[WallpaperState] Load requested")
        
        if (!config) {
            error = "WallpaperConfig is not assigned"
            loaded = true
            console.error("[WallpaperState]", error)
            return
        }
        
        if (!config.persistenceEnabled) {
            console.info("[WallpaperState] Persistence disabled")
            loaded = true
            return
        }
        
        loaded = false
        
        console.info(
        "[WallpaperState] Creating directory:",
        config.stateDirectory
        )
        
        directoryProcess.running = true
    }
    
    function initializeEmptyState() {
        console.info("[WallpaperState] Initializing empty state")
        
        currentWallpaper = ""
        monitorWallpapers = ({})
        history = []
        
        loaded = true
        dirty = true
        
        // Create the initial state file
        save()
    }
    
    function loadFromText(rawText) {
        try {
            if (!rawText || rawText.trim() === "") {
                initializeEmptyState()
                return
            }
            
            const data = JSON.parse(rawText)
            
            currentWallpaper =
            typeof data.currentWallpaper === "string"
            ? data.currentWallpaper
            : ""
            
            monitorWallpapers =
            data.monitorWallpapers
            && typeof data.monitorWallpapers === "object"
            ? data.monitorWallpapers
            : ({})
            
            history = Array.isArray(data.history)
            ? data.history.slice(0, historyLimit)
            : []
            
            loaded = true
            dirty = false
            error = ""
            
            console.info("[WallpaperState] State loaded")
        } catch (exception) {
            error = "Invalid wallpaper state JSON: " + exception
            loaded = true
            console.error("[WallpaperState]", error)
        }
    }
    
    function setWallpaper(path, monitorName) {
        if (!path || typeof path !== "string")
        return
        
        currentWallpaper = path
        
        if (monitorName && typeof monitorName === "string") {
            let updated = Object.assign({}, monitorWallpapers)
            updated[monitorName] = path
            monitorWallpapers = updated
        }
        
        history = [path].concat(
        history.filter(item => item !== path)
        ).slice(0, historyLimit)
        
        scheduleSave()
    }
    
    function setMonitorWallpaper(monitorName, path) {
        if (!monitorName || !path)
        return
        
        let updated = Object.assign({}, monitorWallpapers)
        updated[monitorName] = path
        monitorWallpapers = updated
        
        scheduleSave()
    }
    
    function removeMonitor(monitorName) {
        if (!monitorName || !monitorWallpapers[monitorName])
        return
        
        let updated = Object.assign({}, monitorWallpapers)
        delete updated[monitorName]
        monitorWallpapers = updated
        
        scheduleSave()
    }
    
    function scheduleSave() {
        if (!config || !config.persistenceEnabled)
        return
        
        dirty = true
        saveTimer.restart()
    }
    
    function save() {
        if (!config || !config.persistenceEnabled || !dirty || saving)
        return
        
        const data = {
            version: 1,
            currentWallpaper: currentWallpaper,
            monitorWallpapers: monitorWallpapers,
            history: history
        }
        
        saving = true
        stateFile.setText(JSON.stringify(data, null, 2))
    }
    
    function clear() {
        currentWallpaper = ""
        monitorWallpapers = ({})
        history = []
        
        scheduleSave()
    }
}
