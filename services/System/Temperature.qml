import QtQuick
import Quickshell.Io

QtObject {
    id: service
    
    property real cpu: 0
    property var cores: []
    property bool available: false
    
    property Process readTemperature
    
    property Timer temperaturePoll
    
    function parseTemperature(data) {
        try {
            const sensors = JSON.parse(data);
            const chip = sensors["coretemp-isa-0000"];
            
            if (!chip || !chip["Package id 0"]) {
                service.available = false;
                return;
            }
            
            const packageTemp = chip["Package id 0"].temp1_input;
            
            if (!Number.isFinite(packageTemp)) {
                service.available = false;
                return;
            }
            
            const coreTemps = [];
            
            for (let i = 0; i < 8; i++) {
                const core = chip[`Core ${i}`];
                
                if (core && Number.isFinite(core[`temp${i + 2}_input`])) {
                    coreTemps.push(core[`temp${i + 2}_input`]);
                }
            }
            
            service.cpu = packageTemp;
            service.cores = coreTemps;
            service.available = true;
            
        } catch (error) {
            console.error("Temperature: Failed to parse sensors JSON:", error);
            service.available = false;
        }
    }
    
    readTemperature: Process {
        command: [
            "sensors",
            "-j",
            "coretemp-isa-0000"
        ]
        
        stdout: StdioCollector {
            onStreamFinished: {
                service.parseTemperature(text);
            }
        }
        
        onExited: function(exitCode) {
            if (exitCode !== 0) {
                console.error(
                "Temperature: Failed to read sensors, exit code:",
                exitCode
                );
                
                service.available = false;
            }
        }
    }
    
    temperaturePoll: Timer {
        interval: 2000
        repeat: true
        running: true
        
        onTriggered: {
            if (!service.readTemperature.running)
            service.readTemperature.running = true;
        }
    }
    
    Component.onCompleted: {
        readTemperature.running = true;
    }
}