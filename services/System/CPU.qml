
import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property real usage: 0
    property real frequency: 0
    property var cores: []
    property int coreCount: 8
    property int threadCount: 0
    property bool available: false
    property real frequencyGHz: frequency / 1000
    property string model: ""
    property bool modelAvailable: model.length > 0
    
    property var previousStats: ({})
    property Process readCpu
    property Timer cpuPoll
    
    property Process readFrequency
    
    property Process readTopology
    
    readTopology: Process {
        command: ["lscpu", "-p=CORE,SOCKET"]
        
        stdout: StdioCollector {
            onStreamFinished: {
                const cores = new Set();
                
                for (const line of text.trim().split("\n")) {
                    if (!line || line.startsWith("#"))
                    continue;
                    
                    const parts = line.split(",");
                    
                    if (parts.length < 2)
                    continue;
                    
                    const core = Number(parts[0]);
                    const socket = Number(parts[1]);
                    
                    if (!Number.isInteger(core) || !Number.isInteger(socket))
                    continue;
                    
                    cores.add(socket + ":" + core);
                }
                
                if (cores.size > 0)
                service.coreCount = cores.size;
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "CPU: Failed to read topology, exit code:",
                exitCode
                );
            }
        }
    }
    
    property Process readModel: Process {
        command: ["sh", "-c", "grep -m1 'model name' /proc/cpuinfo | cut -d: -f2-"]
        
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim();
                if (value)
                service.model = value;
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error("CPU: Failed to read model, exit code:", exitCode);
                service.model = "";
            }
        }
    }
    
    function parseStats(data) {
        if (typeof data !== "string" || !data.trim())
        return;
        
        const lines = data.trim().split("\n");
        const currentStats = {};
        
        for (const line of lines) {
            const parts = line.trim().split(/\s+/);
            const name = parts[0];
            
            if (name !== "cpu" && !/^cpu\d+$/.test(name))
            continue;
            
            const values = parts.slice(1).map(Number);
            
            if (values.length < 8 || values.some(value => !Number.isFinite(value)))
            continue;
            
            currentStats[name] = values;
        }
        
        if (!currentStats.cpu) {
            service.available = false;
            return;
        }
        
        const total = calculateUsage(
        currentStats.cpu,
        previousStats.cpu
        );
        
        if (total !== null)
        usage = total;
        else if (!previousStats.cpu)
        usage = 0;
        
        const cpuNames = Object.keys(currentStats)
        .filter(name => /^cpu\d+$/.test(name))
        .sort((a, b) => Number(a.slice(3)) - Number(b.slice(3)));
        
        threadCount = cpuNames.length;
        if (coreCount > 0 && threadCount > 0 && threadCount < coreCount) {
            console.warn("CPU: Logical thread count is lower than physical core count");
        }
        if (cpuNames.length === 0) {
            service.available = false;
            service.previousStats = ({});
            return;
        }
        
        const nextCores = [];
        
        for (const name of cpuNames) {
            const value = calculateUsage(
            currentStats[name],
            previousStats[name]
            );
            
            nextCores.push(value);
        }
        
        cores = nextCores;
        previousStats = currentStats;
        available = true;
    }
    
    function calculateUsage(current, previous) {
        if (!current || !previous || current.length < 8 || previous.length < 8)
        return null;
        
        const totalCurrent = current.slice(0, 8).reduce((a, b) => a + b, 0);
        const totalPrevious = previous.slice(0, 8).reduce((a, b) => a + b, 0);
        
        const idleCurrent = current[3] + current[4];
        const idlePrevious = previous[3] + previous[4];
        
        const totalDelta = totalCurrent - totalPrevious;
        const idleDelta = idleCurrent - idlePrevious;
        
        if (totalDelta <= 0 || idleDelta < 0)
        return null;
        
        return Math.max(0, Math.min(
        100,
        Math.round((1 - idleDelta / totalDelta) * 100)
        ));
    }
    
    readCpu: Process {
        command: ["cat", "/proc/stat"]
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseStats(text);
                
                if (!service.readFrequency.running)
                service.readFrequency.running = true;
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error("CPU: Failed to read /proc/stat, exit code:", exitCode);
                
                service.available = false;
                service.usage = 0;
                service.frequency = 0;
                service.cores = [];
                service.previousStats = ({});
            }
        }
    }
    
    readFrequency: Process {
        command: [
            "cat",
            "/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_avg_freq"
        ]
        
        stdout: StdioCollector {
            onStreamFinished: {
                const value = Number(text.trim());
                
                if (Number.isFinite(value) && value > 0) {
                    service.frequency = value / 1000;
                } else {
                    service.frequency = 0;
                }
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "CPU: Failed to read frequency, exit code:",
                exitCode
                );
                service.frequency = 0;
            }
        }
    }
    
    cpuPoll: Timer {
        interval: 1000
        repeat: true
        running: true
        
        onTriggered: {
            if (!service.readCpu.running)
            service.readCpu.running = true;
        }
    }
    
    Component.onCompleted: {
        readCpu.running = true;
        readTopology.running = true;
        readModel.running = true;
    }
}
