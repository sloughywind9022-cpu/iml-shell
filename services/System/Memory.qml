import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property real total: 0
    property real used: 0
    property real availableMemory: 0
    property real usage: 0
    property bool available: false
    
    property Process readMemory
    
    property Timer memoryPoll
    
    function parseMemory(data) {
        if (typeof data !== "string" || !data.trim()) {
            service.available = false;
            return;
        }
        
        const values = {};
        
        for (const line of data.trim().split("\n")) {
            const match = line.match(/^(\w+):\s+(\d+)/);
            
            if (match)
            values[match[1]] = Number(match[2]);
        }
        
        if (!Number.isFinite(values.MemTotal) || values.MemTotal <= 0 || !Number.isFinite(values.MemAvailable) || values.MemAvailable < 0 || values.MemAvailable > values.MemTotal) {
            service.available = false;
            return;
        }
        
        const totalKB = values.MemTotal;
        const availableKB = values.MemAvailable;
        const usedKB = totalKB - availableKB;
        
        service.total = totalKB / 1024 / 1024;
        service.availableMemory = availableKB / 1024 / 1024;
        service.used = usedKB / 1024 / 1024;
        service.usage = Math.max(
        0,
        Math.min(100, usedKB / totalKB * 100)
        );
        
        service.available = true;
    }
    
    readMemory: Process {
        command: ["cat", "/proc/meminfo"]
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseMemory(text);
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "Memory: Failed to read /proc/meminfo, exit code:",
                exitCode
                );
                
                service.available = false;
            }
        }
    }
    
    memoryPoll: Timer {
        interval: 1000
        repeat: true
        running: true
        
        onTriggered: {
            if (!service.readMemory.running)
            service.readMemory.running = true;
        }
    }
    
    Component.onCompleted: {
        readMemory.running = true;
    }
}