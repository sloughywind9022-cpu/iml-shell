
import QtQuick
import Quickshell.Io

QtObject {
    id: manager
    
    // Session identity
    property string sessionId: "iml-shell"
    property string sessionName: "Immortal Lord Shell"
    property string compositor: "Hyprland"
    
    // Session state
    property string status: "stopped"
    property bool active: false
    property bool safeMode: false
    
    signal sessionStarted(string sessionId)
    signal sessionStopped(string sessionId)
    signal sessionStatusChanged(string status)
    signal safeModeToggled(bool enabled)
    
    signal logoutFailed(int exitCode)
    
    property Process logoutProcess: Process {
        command: ["hyprctl", "dispatch", "hl.dsp.exit()"]
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                manager.active = true
                manager.status = "running"
                manager.sessionStatusChanged(manager.status)
                
                console.error(
                "[ImL][Session] Logout failed, exit code:",
                exitCode
                )
                
                manager.logoutFailed(exitCode)
            }
        }
    }
    
    function initialize() {
        if (active)
        return true
        
        if (sessionId.trim() === "" ||
        sessionName.trim() === "" ||
        compositor.trim() === "") {
            console.error("[ImL][Session] Invalid session identity")
            return false
        }
        
        status = "initializing"
        sessionStatusChanged(status)
        
        active = true
        status = "running"
        
        sessionStatusChanged(status)
        sessionStarted(sessionId)
        
        console.info(
        "[ImL][Session] Session started:",
        sessionId
        )
        
        return true
    }
    
    function logout() {
        if (!active || logoutProcess.running)
        return false
        
        status = "stopping"
        sessionStatusChanged(status)
        
        console.info("[ImL][Session] Requesting Hyprland logout")
        
        logoutProcess.command = [
            "hyprctl",
            "dispatch",
            "hl.dsp.exit()"
        ]
        
        logoutProcess.running = true
        
        return true
    }
    
    function shutdown() {
        if (!active)
        return
        
        status = "stopping"
        sessionStatusChanged(status)
        
        active = false
        status = "stopped"
        
        sessionStatusChanged(status)
        sessionStopped(sessionId)
        
        console.info(
        "[ImL][Session] Session stopped:",
        sessionId
        )
    }
    
    function setSafeMode(enabled) {
        if (safeMode === enabled)
        return
        
        safeMode = enabled
        safeModeToggled(enabled)
        
        console.info(
        "[ImL][Session] Safe Mode:",
        enabled ? "enabled" : "disabled"
        )
    }
}

