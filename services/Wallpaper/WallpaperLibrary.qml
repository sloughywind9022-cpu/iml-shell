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
            
            // Primary library is created by directoryProcess. Never create or move the old library.
            const command = ["sh", "-c",
                'primary="$1"; legacy="$2"; shift 2; status=0; ' +
                'find -H "$primary" "$@" -type f || status=$?; ' +
                'if [ -n "$legacy" ] && [ "$legacy" != "$primary" ] && [ -d "$legacy" ]; then ' +
                'find -H "$legacy" "$@" -type f || status=$?; fi; exit "$status"',
                "iml-wallpaper-scan", config.libraryDirectory, config.legacyLibraryDirectory];
            if (!config.recursiveLibraryScan)
                command.push("-maxdepth", "1");
            return command;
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
        if (!config.libraryDirectory) {
            error = "HOME is unavailable; wallpaper scan skipped";
            return;
        }
        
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
