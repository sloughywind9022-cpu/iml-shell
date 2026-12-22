import QtQuick
import Quickshell.Io
import "SystemIdentity.js" as Identity

QtObject {
    id: service
    property string kernelRelease: ""
    property string distroName: ""
    readonly property bool kernelAvailable: kernelRelease.length > 0
    readonly property bool distroAvailable: distroName.length > 0

    property Process kernelProbe: Process {
        command: ["uname", "-r"]
        stdout: StdioCollector {
            onStreamFinished: service.kernelRelease = Identity.parseKernel(text)
        }
        onExited: function(exitCode) {
            if (exitCode !== 0) service.kernelRelease = ""
        }
    }
    property Process distroProbe: Process {
        // Select one OS release file. Never source or execute its contents.
        command: ["sh", "-c", "if [ -r /etc/os-release ]; then cat /etc/os-release; elif [ -r /usr/lib/os-release ]; then cat /usr/lib/os-release; else exit 1; fi"]
        stdout: StdioCollector {
            onStreamFinished: service.distroName = Identity.parseDistro(text)
        }
        onExited: function(exitCode) {
            if (exitCode !== 0) service.distroName = ""
        }
    }
    Component.onCompleted: {
        kernelProbe.running = true
        distroProbe.running = true
    }
}
