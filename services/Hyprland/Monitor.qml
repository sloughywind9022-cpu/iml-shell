import QtQuick
import Quickshell
import Quickshell.Hyprland as QsHyprland
import "OutputProjection.js" as Output

QtObject {
    id: service
    property var syncService: null
    readonly property var all: QsHyprland.Hyprland.monitors
    readonly property var focused: QsHyprland.Hyprland.focusedMonitor
    readonly property string focusedName: focused?.name ?? ""
    readonly property var names: Output.connectedNames(all?.values ?? [], Quickshell.screens)
    readonly property var selectedScreen: Output.selectScreen(Quickshell.screens, names, focusedName)
    readonly property string selectedMonitorName: Output.monitorNameForScreen(selectedScreen, names)
    readonly property int width: focused?.width ?? 0
    readonly property int height: focused?.height ?? 0
    readonly property real scale: focused?.scale ?? 1.0
    readonly property int x: focused?.x ?? 0
    readonly property int y: focused?.y ?? 0
    function hasOutput(name) { return typeof name === "string" && names.includes(name) }
    function refresh() { return syncService?.refreshMonitors() ?? false }
}
