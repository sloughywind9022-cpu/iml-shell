// services/Power/Inhibit.qml
import QtQuick
import Quickshell.Io
import Quickshell.Wayland

QtObject {
    id: service
    
    property bool active: false
    property var targetWindow: null
    property string startedAt: ""
    
    readonly property string titleText: "Keep awake"
    readonly property string subtitleText: active ? "Preventing sleep mode" : "Allowing sleep mode"
    readonly property string badgeText: active && startedAt !== "" ? ("Active since " + startedAt) : ""
    
    // Wayland idle-inhibit protocol gốc (chặn hypridle tự khóa/tắt màn hình)
    property IdleInhibitor waylandInhibitor: IdleInhibitor {
        enabled: service.active && service.targetWindow !== null
        window: service.targetWindow
    }
    
    // Chặn systemd-logind suspend/sleep
    property Process logindInhibitor: Process {
        command: [
            "systemd-inhibit",
            "--what=idle:sleep",
            "--who=ImL-Shell",
            "--why=Keep awake enabled",
            "--mode=block",
            "sleep", "infinity"
        ]
        running: service.active
    }
    
    function enable() {
        if (!active) {
            startedAt = Qt.formatDateTime(new Date(), "HH:mm")
            active = true
        }
    }
    
    function disable() {
        active = false
        startedAt = ""
    }
    
    function toggle() {
        if (active)
        disable()
        else
        enable()
    }
}
