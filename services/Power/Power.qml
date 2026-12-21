import QtQuick
import Quickshell.Io
import "../System/Hardware.js" as HW

QtObject {
    id: service

    property string profile: ""
    property var profiles: []
    readonly property bool available: profiles.length > 0 && profile !== ""
    signal profileSwitched()

    property Process profileReader: Process {
        command: ["sh", "-c", "if command -v powerprofilesctl >/dev/null 2>&1; then LC_ALL=C powerprofilesctl list 2>/dev/null; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const result = HW.parsePowerProfiles(text)
                const previous = service.profile
                service.profiles = result.profiles
                service.profile = result.active
                if (previous !== "" && service.profile !== "" && previous !== service.profile)
                    service.profileSwitched()
            }
        }
    }

    function refresh() {
        if (!profileReader.running && !profileSetter.running) profileReader.running = true
    }

    property Process profileSetter: Process {
        onExited: function(exitCode) {
            service.refresh()
        }
    }

    property Timer profilePoll: Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: service.refresh()
    }

    Component.onCompleted: refresh()

    function setProfile(value) {
        if (!available || !profiles.includes(value) || profileSetter.running || profileReader.running)
            return
        profileSetter.command = ["powerprofilesctl", "set", value]
        profileSetter.running = true
    }
}
