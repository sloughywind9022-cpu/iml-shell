import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property real usage: 0
    property real memoryUsed: 0
    property real memoryTotal: 0
    property real temperature: 0
    property real power: 0
    property real powerLimit: 0
    property bool available: false
    
    property Process readGpu
    
    property Timer gpuPoll
    
    function parseGpu(data) {
        const values = data.trim().split(",");
        
        if (values.length < 6) {
            service.available = false;
            return;
        }
        
        const numbers = values.map(value => {
            const parsed = Number(value.trim());
            
            return Number.isFinite(parsed) ? parsed : null;
        });
        
        if (numbers.slice(0, 5).some(value => value === null)) {
            service.available = false;
            return;
        }
        
        service.usage = numbers[0];
        service.memoryUsed = numbers[1];
        service.memoryTotal = numbers[2];
        service.temperature = numbers[3];
        service.power = numbers[4];
        service.powerLimit = numbers[5] ?? 0;
        
        service.available = true;
    }
    
    readGpu: Process {
        command: [
            "nvidia-smi",
            "--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu,power.draw,power.limit",
            "--format=csv,noheader,nounits"
        ]
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseGpu(text);
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "GPU: Failed to read NVIDIA statistics, exit code:",
                exitCode
                );
                
                service.available = false;
            }
        }
    }
    
    gpuPoll: Timer {
        interval: 2000
        repeat: true
        running: true
        
        onTriggered: {
            if (!service.readGpu.running)
            service.readGpu.running = true;
        }
    }
    
    Component.onCompleted: {
        readGpu.running = true;
    }
}