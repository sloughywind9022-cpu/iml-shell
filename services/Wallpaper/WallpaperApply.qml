
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property var outputService: null

    // Dependencies
    property var config: null
    property var library: null
    property var state: null
    property var backendConfig: null
    property var backend: null
    
    // Apply state
    property bool applying: false
    property string pendingPath: ""
    property string pendingMonitor: ""
    property bool pendingRestore: false
    property string error: ""
    property int retryCount: 0
    property int maxRetries: 10
    
    signal applied(string path, string monitor)
    signal applyFailed(string message)
    
    // Configuration writer
    property Connections configConnections: Connections {
        target: service.backendConfig
        
        function onWriteCompleted() {
            if (!service.applying)
            return
            
            service.startBackend()
        }
        
        function onWriteFailed(message) {
            service.fail(message)
        }
    }
    
    // Backend lifecycle
    property Connections backendConnections: Connections {
        target: service.backend
        ? service.backend.backendProcess
        : null
        
        function onStarted() {
            if (!service.applying)
            return
            
            service.runHelper()
        }
        
        function onExited(exitCode, exitStatus) {
            if (!service.applying)
            return
            
            if (exitCode !== 0) {
                service.fail(
                "hyprpaper exited while applying wallpaper. Exit code: "
                + exitCode
                )
            }
        }
    }
    
    // IPC helper process
    property Process helperProcess: Process {
        command: service.config
        ? [
            service.config.ipcExecutable,
            "apply",
            service.pendingPath,
            service.pendingMonitor,
            service.config.defaultFitMode
        ]
        : []
        
        onExited: (exitCode, exitStatus) => {
            if (!service.applying)
            return
            
            if (exitCode === 0) {
                service.finishApply()
                return
            }
            
            // Exit code 2 means backend/socket unavailable.
            if (exitCode === 2
            && service.retryCount < service.maxRetries) {
                service.retryCount++
                service.retryTimer.restart()
                
                if (service.config.debugLogging) {
                    console.info(
                    "[WallpaperApply] IPC retry:",
                    service.retryCount
                    )
                }
                
                return
            }
            
            service.fail(
            "IPC apply failed. Exit code: " + exitCode
            )
        }
        
        stdout: StdioCollector {
            onStreamFinished: {
                const output = text.trim()
                
                if (output.length > 0)
                console.info("[WallpaperIPC]", output)
            }
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                const output = text.trim()
                
                if (output.length > 0)
                console.warn("[WallpaperIPC]", output)
            }
        }
    }
    
    // Retry socket connection
    property Timer retryTimer: Timer {
        interval: 200
        repeat: false
        
        onTriggered: {
            if (service.applying)
            service.runHelper()
        }
    }
    
    function request(path, monitorName, restoreMode = false) {
        if (applying) {
            error = "Another wallpaper operation is in progress"
            return false
        }
        
        if (!config || !library || !state
        || !backendConfig || !backend) {
            error = "WallpaperApply dependencies are missing"
            return false
        }
        
        if (!path || !library.contains(path)) {
            error = "Wallpaper does not exist in the library"
            return false
        }
        
        if (!outputService?.hasOutput(monitorName)) {
            error = "Monitor is not connected: " + monitorName
            return false
        }
        
        pendingPath = path
        pendingMonitor = monitorName
        pendingRestore = restoreMode
        retryCount = 0
        applying = true
        error = ""
        
        // Backend already running: apply directly.
        if (backend.running) {
            runHelper()
            return true
        }
        
        // Backend is currently starting: wait for onStarted.
        if (backend.starting)
        return true
        
        // Generate an empty config. Wallpaper changes are
        // exclusively handled through the private IPC helper.
        backendConfig.setAssignments({})
        backendConfig.write()
        
        return true
    }
    
    function startBackend() {
        if (!applying)
        return
        
        if (!outputService?.hasOutput(pendingMonitor)) {
            fail("Monitor disconnected: " + pendingMonitor)
            return
        }
        if (backend.running || backend.starting)
        return

        if (!backend.start()) {
            fail(
            backend.error || "Failed to start hyprpaper"
            )
        }
    }
    
    function runHelper() {
        if (!applying || helperProcess.running)
        return
        
        if (!outputService?.hasOutput(pendingMonitor)) {
            fail("Monitor disconnected: " + pendingMonitor)
            return
        }
        retryTimer.stop()
        helperProcess.running = true
    }
    
    function finishApply() {
        if (!applying)
        return
        
        if (!outputService?.hasOutput(pendingMonitor)) {
            fail("Monitor disconnected: " + pendingMonitor)
            return
        }
        const completedPath = pendingPath
        const completedMonitor = pendingMonitor
        const wasRestore = pendingRestore
        
        // Restore must not modify persistent state or history.
        if (!wasRestore) {
            state.setWallpaper(
            completedPath,
            completedMonitor
            )
        }
        
        pendingPath = ""
        pendingMonitor = ""
        pendingRestore = false
        applying = false
        retryCount = 0
        error = ""
        
        console.info(
        "[WallpaperApply] Applied:",
        completedPath,
        completedMonitor,
        wasRestore ? "(restore)" : ""
        )
        
        applied(completedPath, completedMonitor)
    }
    
    function fail(message) {
        if (!applying)
        return
        
        retryTimer.stop()
        
        error = message
        applying = false
        
        pendingPath = ""
        pendingMonitor = ""
        pendingRestore = false
        retryCount = 0
        
        console.error("[WallpaperApply]", error)
        applyFailed(error)
    }
}
