import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property string currentAction: ""
    property string lastError: ""
    property int lastExitCode: 0
    
    readonly property bool busy: actionProcess.running
    
    signal actionFinished(string action, int exitCode)
    
    property Process actionProcess: Process {
        command: []
        
        onExited: (exitCode, exitStatus) => {
            const action = service.currentAction
            
            service.lastExitCode = exitCode
            service.currentAction = ""
            
            if (exitCode === 0) {
                service.lastError = ""
                console.info(
                "[PowerActions] Completed:",
                action
                )
            } else {
                service.lastError =
                "systemctl " + action +
                " exited with code " + exitCode
                
                console.error(
                "[PowerActions] Failed:",
                service.lastError
                )
            }
            
            service.actionFinished(action, exitCode)
        }
    }
    
    function execute(action) {
        const allowedActions = [
            "suspend",
            "reboot",
            "poweroff"
        ]
        
        if (!allowedActions.includes(action))
        return false
        
        if (actionProcess.running)
        return false
        
        currentAction = action
        lastError = ""
        
        actionProcess.command = [
            "systemctl",
            action
        ]
        
        actionProcess.running = true
        
        return true
    }
    
    function suspend() {
        return execute("suspend")
    }
    
    function reboot() {
        return execute("reboot")
    }
    
    function poweroff() {
        return execute("poweroff")
    }
}