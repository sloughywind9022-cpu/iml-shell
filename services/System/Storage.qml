import QtQuick
import Quickshell.Io
import "../../config/PollPolicy.js" as PollPolicy

QtObject {
    id: service

    property bool foreground: false
    readonly property int pollInterval: PollPolicy.interval("storage", foreground)
    onForegroundChanged: {
        if (foreground) Qt.callLater(function() {
            if (PollPolicy.shouldRefresh(service.foreground, service.readStorage.running))
                service.readStorage.running = true
        })
    }
    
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
            
            const mount = values.slice(6).join(" ");
            const filesystem = values[1];
            const device = values[0];

            const hiddenRoots = [
                "/boot", "/efi", "/proc", "/sys", "/dev",
                "/run", "/tmp", "/var", "/usr", "/etc",
                "/snap", "/nix"
            ];

            const userMount = [
                "/run/media", "/var/home", "/var/mnt"
            ].some(path =>
                mount === path || mount.startsWith(path + "/"));

            const systemMount = !userMount && hiddenRoots.some(path =>
                mount === path || mount.startsWith(path + "/"));

            const virtualTypes = [
                "efivarfs", "tmpfs", "devtmpfs", "squashfs",
                "ramfs", "proc", "sysfs", "devpts",
                "cgroup", "cgroup2", "autofs"
            ];

            if (size <= 0 || systemMount
                || virtualTypes.includes(filesystem)
                || (mount !== "/" && device.startsWith("/dev/loop")))
                continue;

            result.push({
                device: values[0],
                filesystem: values[1],
                size: size,
                used: used,
                available: available,
                usage: usage,
                mount: mount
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
        interval: Math.max(1, service.pollInterval)
        repeat: true
        running: service.pollInterval > 0
        
        onTriggered: {
            if (!service.readStorage.running)
            service.readStorage.running = true;
        }
    }
    
    Component.onCompleted: {
        readStorage.running = true;
    }
}