
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    signal writeCompleted()
    signal writeFailed(string message)
    
    // Dependencies
    property var config: null
    
    // Current monitor assignments
    property var assignments: ({})
    
    // Configuration writer state
    property bool writing: false
    property string error: ""
    property bool configFileInitialized: false
    
    // Create configuration directory
    property Process directoryProcess: Process {
        command: service.config
        ? ["mkdir", "-p", service.config.serviceConfigDirectory]
        : []
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                service.fail(
                "Cannot create wallpaper config directory"
                );
                return;
            }
            
            service.writeConfig();
        }
        
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0)
                console.error("[WallpaperBackendConfig]", text);
            }
        }
    }
    
    // Configuration file writer
    property FileView outputFile: FileView {
        path: service.config
        ? service.config.backendConfigFile
        : ""
        
        preload: false
        printErrors: false
        
        onSaved: {
            service.writing = false;
            service.error = "";
            
            console.info(
            "[WallpaperBackendConfig] Configuration written:",
            path
            );
            
            service.writeCompleted();
        }
        
        onSaveFailed: error => {
            service.fail(
            "Failed to write hyprpaper config: " + error
            );
        }
        
        Component.onCompleted: {
            // Prevent unnecessary initial read of a file
            // that has not been generated yet.
        }
    }
    
    function fail(message) {
        writing = false;
        error = message;
        
        console.error("[WallpaperBackendConfig]", message);
        writeFailed(message);
    }
    
    function safeValue(value) {
        if (typeof value !== "string")
        return "";
        
        return value
        .replace(/[\r\n]/g, "")
        .trim();
    }
    
    function buildConfig() {
        let lines = [
            "# ImL Shell - Wallpaper Service",
            "# Generated automatically. Do not edit manually.",
            ""
        ];
        
        const names = Object.keys(assignments).sort();
        
        for (const monitorName of names) {
            const path = safeValue(assignments[monitorName]);
            
            if (!path)
            continue;
            
            lines.push("wallpaper {");
            lines.push("    monitor = " + safeValue(monitorName));
            lines.push("    path = " + path);
            lines.push("    fit_mode = cover");
            lines.push("}");
            lines.push("");
        }
        
        return lines.join("\n");
    }
    
    function setAssignments(newAssignments) {
        if (!newAssignments || typeof newAssignments !== "object")
        return;
        
        assignments = Object.assign({}, newAssignments);
    }
    
    function write() {
        if (!config || writing)
        return;
        
        writing = true;
        error = "";
        
        directoryProcess.running = true;
    }
    
    function writeConfig() {
        if (!config) {
            fail("WallpaperConfig is not assigned");
            return;
        }
        
        outputFile.setText(buildConfig());
    }
}
