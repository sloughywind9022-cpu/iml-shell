import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: service
    
    property string profile: "balanced"
    property Process profileReader: Process {
        id: profileReader
        
        command: ["powerprofilesctl", "get"]
        
        stdout: StdioCollector {
            onStreamFinished: {
                const result = text.trim();
                
                if (["power-saver", "balanced", "performance"].includes(result))
                service.profile = result;
            }
        }
    }
    property Process profileSetter: Process {
        command: ["powerprofilesctl", "set", "balanced"]
        
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                const selected = command[2];
                
                if (["power-saver", "balanced", "performance"].includes(selected))
                service.profile = selected;
            }
            
        }
    }
    property Process profileMonitor: Process {
        command: [
            "gdbus",
            "monitor",
            "--system",
            "--dest", "net.hadess.PowerProfiles",
            "--object-path", "/net/hadess/PowerProfiles"
        ]
        
        onStarted: {
            console.log("PPD monitor started:", processId);
        }
        
        stdout: SplitParser {
            splitMarker: "\n"
            
            onRead: data => {
                const match = data.match(
                /'ActiveProfile': <'(power-saver|balanced|performance)'>/
                );
                
                if (match && service.profile !== match[1]) {
                    service.profile = match[1];
                }
            }
        }
        
        Component.onCompleted: {
            running = true;
        }
    }
    Component.onCompleted: {
        profileReader.running = true;
    }
    
    function setProfile(value) {
        if (!["power-saver", "balanced", "performance"].includes(value))
        return;
        
        if (profileSetter.running) {
            return;
        }
        
        profileSetter.command = [
            "powerprofilesctl",
            "set",
            value
        ];
        
        profileSetter.running = true;
    }
}