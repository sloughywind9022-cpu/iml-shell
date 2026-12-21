import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property var partitions: []
    property bool available: false
    
    property Process readStorage
    
    property Timer storagePoll
    
    function parseStorage(data) {
        const lines = data.trim().split("\n").slice(1);
        const result = [];
        
        for (const line of lines) {
            const values = line.trim().split(/\s+/);
            
            if (values.length < 7)
            continue;
            
            const size = Number(values[2]);
            const used = Number(values[3]);
            const available = Number(values[4]);
            const usage = Number(values[5].replace("%", ""));
            
            if (![size, used, available, usage].every(Number.isFinite))
            continue;
            
            result.push({
                device: values[0],
                filesystem: values[1],
                size: size,
                used: used,
                available: available,
                usage: usage,
                mount: values.slice(6).join(" ")
            });
        }
        
        service.partitions = result.filter((part, index) => result.findIndex(p => p.mount === part.mount) === index);
        service.available = result.length > 0;
    }
    
    readStorage: Process {
        command: [
            "df",
            "-B1",
            "--output=source,fstype,size,used,avail,pcent,target",
            "-l", "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs"
        ]
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseStorage(text);
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "Storage: Failed to read disk usage, exit code:",
                exitCode
                );
                
                service.available = false;
            }
        }
    }
    
    storagePoll: Timer {
        interval: 10000
        repeat: true
        running: true
        
        onTriggered: {
            if (!service.readStorage.running)
            service.readStorage.running = true;
        }
    }
    
    Component.onCompleted: {
        readStorage.running = true;
    }
}