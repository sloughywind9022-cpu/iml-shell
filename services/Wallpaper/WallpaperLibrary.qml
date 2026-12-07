import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    // Configuration dependency
    property var config: null
    
    // Library state
    property var wallpapers: []
    property bool scanning: false
    property string error: ""
    
    readonly property int count: wallpapers.length
    readonly property bool available: count > 0
    
    // Create library directory before scanning
    property Process directoryProcess: Process {
        command: config
        ? ["mkdir", "-p", config.libraryDirectory]
        : []
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                service.scanProcess.running = true;
            } else {
                service.scanning = false;
                service.error = "Failed to create wallpaper library directory";
                console.error("[WallpaperLibrary]", service.error);
            }
        }
    }
    
    // Scan wallpaper files
    property Process scanProcess: Process {
        command: {
            if (!config)
            return [];
            
            return config.recursiveLibraryScan
            ? ["find", config.libraryDirectory, "-type", "f"]
            : ["find", config.libraryDirectory, "-maxdepth", "1", "-type", "f"];
        }
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseResults(text);
            }
        }
        
        onExited: (exitCode, exitStatus) => {
            service.scanning = false;
            
            if (exitCode !== 0) {
                service.error = "Wallpaper library scan failed";
                console.error(
                "[WallpaperLibrary]",
                service.error,
                "Exit code:",
                exitCode
                );
            }
        }
    }
    
    function scan() {
        if (!config || scanning)
        return;
        
        scanning = true;
        error = "";
        
        wallpapers = [];
        
        directoryProcess.running = true;
    }
    
    function parseResults(data) {
        if (typeof data !== "string")
        return;
        
        const extensions = config.supportedExtensions;
        const results = [];
        
        for (const line of data.split("\n")) {
            const path = line.trim();
            
            if (!path)
            continue;
            
            const dotIndex = path.lastIndexOf(".");
            
            if (dotIndex < 0)
            continue;
            
            const extension = path
            .slice(dotIndex + 1)
            .toLowerCase();
            
            if (!extensions.includes(extension))
            continue;
            
            results.push(path);
        }
        
        results.sort((a, b) => a.localeCompare(b));
        
        wallpapers = results;
        
        console.info(
        "[WallpaperLibrary] Found",
        wallpapers.length,
        "wallpapers"
        );
    }
    
    function getRandomWallpaper() {
        if (!available)
        return "";
        
        const index = Math.floor(Math.random() * wallpapers.length);
        
        return wallpapers[index];
    }
    
    function contains(path) {
        return wallpapers.includes(path);
    }
}
