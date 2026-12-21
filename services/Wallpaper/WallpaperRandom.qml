
import QtQuick

QtObject {
    id: service
    
    // Dependencies
    property var config: null
    property var library: null
    property var state: null
    property var apply: null
    
    // Random state
    property bool enabled: false
    property bool busy: false
    property string error: ""
    
    readonly property int wallpaperCount:
    library ? library.count : 0
    
    
    function randomWallpaper(monitorName = "") {
        if (!monitorName) {
            error = "No connected output selected";
            return false;
        }
        if (busy) {
            error = "Random selection is already running";
            return false;
        }
        
        if (!library || !library.available) {
            error = "Wallpaper library is empty";
            return false;
        }
        
        if (!apply || !state) {
            error = "Random service dependencies are missing";
            return false;
        }
        
        let candidates = library.wallpapers.slice();
        const current = state.monitorWallpapers[monitorName] || "";
        
        if (candidates.length > 1 && current) {
            candidates = candidates.filter(
            path => path !== current
            );
        }
        
        if (candidates.length === 0) {
            error = "No wallpaper candidates available";
            return false;
        }
        
        const index = Math.floor(
        Math.random() * candidates.length
        );
        
        const selected = candidates[index];
        
        busy = true;
        error = "";
        
        const accepted = apply.request(selected, monitorName);
        
        if (!accepted) {
            busy = false;
            error = apply.error || "Random wallpaper request failed";
            return false;
        }
        
        console.info("[WallpaperRandom] Selected:", selected);
        return true;
    }
    
    
    function setEnabled(value) {
        enabled = Boolean(value);
    }
    
    property Connections applyConnections: Connections {
        target: service.apply
        
        function onApplied(path, monitor) {
            service.busy = false;
        }
        
        function onApplyFailed(message) {
            service.busy = false;
            service.error = message;
        }
    }
}
