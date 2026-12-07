import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: service
    
    readonly property string homeDir: Quickshell.env("HOME") ?? ""
    readonly property string scriptPath: homeDir + "/.local/bin/iml-bridge.py"
    readonly property bool running: bridgeProcess.running
    
    property Process bridgeProcess: Process {
        command: ["python3", service.scriptPath]
        running: service.homeDir !== ""
        
        onStarted: {
            console.info("[Bridge] Started:", service.scriptPath)
        }
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.error("[Bridge] Exited with code:", exitCode)
            }
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                const err = text.trim()
                if (err.length > 0)
                console.warn("[Bridge]", err)
            }
        }
    }
}