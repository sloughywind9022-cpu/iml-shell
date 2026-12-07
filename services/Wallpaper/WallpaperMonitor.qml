
import QtQuick

QtObject {
    id: service
    
    // Dependencies
    property var state: null
    property var library: null
    property var apply: null
    
    // Monitor data supplied by the parent service
    property var monitors: []
    
    readonly property int monitorCount: monitors.length
    
    property string error: ""
    
    function setMonitors(monitorList) {
        if (!Array.isArray(monitorList)) {
            error = "Invalid monitor list";
            return false;
        }
        
        monitors = monitorList.filter(
        monitor => monitor
        && typeof monitor.name === "string"
        && monitor.name.length > 0
        );
        
        error = "";
        
        return true;
    }
    
    function getWallpaper(monitorName) {
        if (!state || !monitorName)
        return "";
        
        return state.monitorWallpapers[monitorName] || "";
    }
    
    function assignWallpaper(monitorName, path) {
        if (!apply || !library) {
            error = "Monitor service dependencies are missing";
            return false;
        }
        
        if (!monitors.some(
        monitor => monitor.name === monitorName
        )) {
            error = "Monitor not found: " + monitorName;
            return false;
        }
        
        if (!library.contains(path)) {
            error = "Wallpaper does not exist in the library";
            return false;
        }
        
        return apply.request(path, monitorName);
    }
    
    function getAssignments() {
        if (!state)
        return ({});
        
        return Object.assign(
        {},
        state.monitorWallpapers
        );
    }
    
    function clearAssignment(monitorName) {
        if (!state || !monitorName)
        return false;
        
        state.removeMonitor(monitorName);
        
        return true;
    }
}
