
import QtQuick
import Quickshell.Hyprland as QsHyprland

QtObject {
    id: service

    readonly property var all:
        QsHyprland.Hyprland.monitors

    readonly property var focused:
        QsHyprland.Hyprland.focusedMonitor

    readonly property string focusedName:
        focused?.name ?? ""

    readonly property int width:
        focused?.width ?? 0

    readonly property int height:
        focused?.height ?? 0

    readonly property real scale:
        focused?.scale ?? 1.0

    readonly property int x:
        focused?.x ?? 0

    readonly property int y:
        focused?.y ?? 0

    function refresh() {
        QsHyprland.Hyprland.refreshMonitors()
    }
}
