
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    // Dependencies
    property var config: null
    
    // Backend state
    readonly property bool running: backendProcess.running
    property bool starting: false
    property bool stopping: false
    property int lastExitCode: -1
    property string error: ""
    
    // Managed hyprpaper process
    property Process backendProcess: Process {
        command: service.config
        ? [
            service.config.executable,
            ...service.config.backendArguments
        ]
        : []
        
        onStarted: {
            service.starting = false
            service.stopping = false
            service.error = ""
            
            console.info("[WallpaperBackend] hyprpaper started")
        }
        
        onExited: (exitCode, exitStatus) => {
            service.starting = false
            service.lastExitCode = exitCode
            
            const wasStopping = service.stopping
            service.stopping = false
            
            if (exitCode !== 0 && !wasStopping) {
                service.error = "hyprpaper exited unexpectedly"
                
                console.error(
                "[WallpaperBackend]",
                service.error,
                "Exit code:",
                exitCode
                )
            }
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                const output = text.trim()
                
                if (output.length > 0)
                console.warn("[hyprpaper]", output)
            }
        }
    }
    
    function start() {
        if (!config) {
            error = "WallpaperConfig is not assigned"
            console.error("[WallpaperBackend]", error)
            return false
        }
        
        if (backendProcess.running || starting)
        return false
        
        error = ""
        starting = true
        stopping = false
        backendProcess.running = true
        
        return true
    }
    
    function stop() {
        if (!backendProcess.running)
        return false
        
        stopping = true
        backendProcess.running = false
        
        return true
    }
}
